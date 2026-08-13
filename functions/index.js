const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

// Initialize Firebase Admin SDK
initializeApp();

const db = getFirestore();

/**
 * Calculates the Haversine distance between two geographic coordinates in kilometers.
 * Uses pure mathematics without relying on any paid third-party geolocation APIs.
 *
 * @param {number} lat1 - Latitude of point 1 in degrees
 * @param {number} lon1 - Longitude of point 1 in degrees
 * @param {number} lat2 - Latitude of point 2 in degrees
 * @param {number} lon2 - Longitude of point 2 in degrees
 * @returns {number} Distance in kilometers
 */
function calculateHaversineDistance(lat1, lon1, lat2, lon2) {
  const EARTH_RADIUS_KM = 6371; // Earth's mean radius in kilometers

  const toRadians = (degrees) => (degrees * Math.PI) / 180;

  const dLat = toRadians(lat2 - lat1);
  const dLon = toRadians(lon2 - lon1);

  const radLat1 = toRadians(lat1);
  const radLat2 = toRadians(lat2);

  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(radLat1) * Math.cos(radLat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

  return EARTH_RADIUS_KM * c;
}

/**
 * Cloud Function triggered when a new job document is created in "jobs/{jobId}".
 *
 * 1. Query the "workers" collection for workers matching the job's trade.
 * 2. Compute distance from each worker's GeoPoint to the job's GeoPoint using Haversine formula.
 * 3. Sort by distance and take the closest 5.
 * 4. Send an FCM push notification to those 5 workers with the job description.
 */
exports.notifyClosestWorkersOnJobCreated = onDocumentCreated(
  "jobs/{jobId}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      console.log("No snapshot data associated with the event.");
      return;
    }

    const jobData = snapshot.data();
    const jobId = event.params.jobId;

    console.log(`Processing new job post: ID=${jobId}, Trade=${jobData.trade}`);

    // Validate job location (GeoPoint)
    const jobLocation = jobData.location;
    if (
      !jobLocation ||
      typeof jobLocation.latitude !== "number" ||
      typeof jobLocation.longitude !== "number"
    ) {
      console.error(`Job ${jobId} does not contain a valid GeoPoint location.`);
      return;
    }

    const jobTrade = jobData.trade;
    if (!jobTrade) {
      console.error(`Job ${jobId} is missing a trade field.`);
      return;
    }

    try {
      // 1. Query workers matching the job's trade
      const workersSnapshot = await db
        .collection("workers")
        .where("trade", "==", jobTrade)
        .get();

      if (workersSnapshot.empty) {
        console.log(`No workers found matching trade: ${jobTrade}`);
        return;
      }

      const workersWithDistance = [];

      // 2. Compute distance from each worker's GeoPoint to the job's GeoPoint
      workersSnapshot.forEach((doc) => {
        const workerData = doc.data();
        const workerLocation = workerData.location;

        if (
          workerLocation &&
          typeof workerLocation.latitude === "number" &&
          typeof workerLocation.longitude === "number"
        ) {
          const distanceKm = calculateHaversineDistance(
            jobLocation.latitude,
            jobLocation.longitude,
            workerLocation.latitude,
            workerLocation.longitude
          );

          workersWithDistance.push({
            id: doc.id,
            name: workerData.name || "Worker",
            fcmToken: workerData.fcmToken || null,
            distanceKm: distanceKm,
          });
        } else {
          console.warn(`Worker document ${doc.id} missing valid location, skipping.`);
        }
      });

      if (workersWithDistance.length === 0) {
        console.log("No matching workers with valid location coordinates found.");
        return;
      }

      // 3. Sort by distance and take the closest 5 workers
      workersWithDistance.sort((a, b) => a.distanceKm - b.distanceKm);
      const closest5Workers = workersWithDistance.slice(0, 5);

      console.log(
        `Selected top ${closest5Workers.length} closest worker(s):`,
        closest5Workers.map((w) => `${w.id} (${w.distanceKm.toFixed(2)} km)`)
      );

      // 4. Send FCM push notification to those 5 workers
      const tokens = closest5Workers
        .map((w) => w.fcmToken)
        .filter((token) => typeof token === "string" && token.trim().length > 0);

      const jobDescription =
        jobData.description || "A new job matching your trade is available near you.";

      if (tokens.length > 0) {
        const payload = {
          notification: {
            title: `New ${jobTrade} Job Request`,
            body: jobDescription,
          },
          data: {
            jobId: jobId,
            trade: jobTrade,
            urgency: jobData.urgency || "Now",
          },
          tokens: tokens,
        };

        const response = await getMessaging().sendEachForMulticast(payload);
        console.log(
          `FCM notifications sent: ${response.successCount} succeeded, ${response.failureCount} failed.`
        );
      } else {
        console.log(
          "None of the closest 5 workers have an FCM token ('fcmToken') set on their document. " +
            "Ensure worker app saves 'fcmToken' in 'workers/{uid}' on login/token refresh."
        );
      }
    } catch (error) {
      console.error(`Error processing job creation notification for job ${jobId}:`, error);
    }
  }
);
