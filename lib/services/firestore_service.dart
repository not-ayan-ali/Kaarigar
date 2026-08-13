import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static const _readTimeout = Duration(seconds: 10);
  static const _writeTimeout = Duration(seconds: 15);
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  double calculateHaversineDistance(GeoPoint a, GeoPoint b) {
    const r = 6371.0; // Earth's radius in km
    final dLat = (b.latitude - a.latitude) * pi / 180;
    final dLng = (b.longitude - a.longitude) * pi / 180;
    final lat1 = a.latitude * pi / 180;
    final lat2 = b.latitude * pi / 180;
    final h = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLng / 2) * sin(dLng / 2) * cos(lat1) * cos(lat2);
    return r * 2 * atan2(sqrt(h), sqrt(1 - h));
  }

  Future<void> createUser({
    required String uid,
    required String email,
    required String role,
  }) async {
    await _db.collection('users').doc(uid).set({
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(_writeTimeout);
  }

  Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get().timeout(_readTimeout);
    return doc.data()?['role'] as String?;
  }

  Future<void> createWorkerProfile({
    required String uid,
    required String name,
    required String trade,
    required String serviceArea,
    required double priceMin,
    required double priceMax,
    required String phoneNumber,
    required GeoPoint location,
  }) async {
    await _db.collection('workers').doc(uid).set({
      'name': name,
      'trade': trade,
      'serviceArea': serviceArea,
      'priceMin': priceMin,
      'priceMax': priceMax,
      'phoneNumber': phoneNumber,
      'location': location,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> hasWorkerProfile(String uid) async {
    final doc = await _db.collection('workers').doc(uid).get().timeout(_readTimeout);
    return doc.exists;
  }

  Future<String?> getWorkerTrade(String uid) async {
    final doc = await _db.collection('workers').doc(uid).get().timeout(_readTimeout);
    return doc.data()?['trade'] as String?;
  }

  Future<GeoPoint?> getWorkerLocation(String uid) async {
    final doc = await _db.collection('workers').doc(uid).get().timeout(_readTimeout);
    return doc.data()?['location'] as GeoPoint?;
  }

  Stream<QuerySnapshot> getOpenJobsForWorkerStream(String workerId) {
    print('getOpenJobsForWorkerStream called with workerId: $workerId');
    return _db
        .collection('jobs')
        .where('matchedWorkers', arrayContains: workerId)
        .where('status', isEqualTo: 'open')
        .snapshots()
        .map((snapshot) {
          print('getOpenJobsForWorkerStream returned ${snapshot.docs.length} docs for worker $workerId');
          return snapshot;
        });
  }

  Stream<DocumentSnapshot> getJobStream(String jobId) {
    return _db.collection('jobs').doc(jobId).snapshots();
  }

  Future<List<Map<String, dynamic>>> getWorkersByIds(List<String> workerIds) async {
    if (workerIds.isEmpty) return [];
    final futures = workerIds.map((id) =>
        _db.collection('workers').doc(id).get().timeout(_readTimeout));
    final snapshots = await Future.wait(futures);
    final List<Map<String, dynamic>> result = [];
    for (final doc in snapshots) {
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        data['uid'] = doc.id;
        result.add(data);
      }
    }
    return result;
  }

  Stream<QuerySnapshot> getCustomerJobsStream(String customerId) {
    return _db
        .collection('jobs')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<Map<String, dynamic>?> getWorkerProfile(String uid) async {
    final doc = await _db.collection('workers').doc(uid).get().timeout(_readTimeout);
    if (!doc.exists) return null;
    final data = doc.data()!;
    data['uid'] = doc.id;
    return data;
  }

  Future<void> deleteJob(String jobId) async {
    await _db.collection('jobs').doc(jobId).delete().timeout(_writeTimeout);
  }

  Future<void> updateJob({
    required String jobId,
    required String description,
    required double price,
    required String urgency,
  }) async {
    await _db.collection('jobs').doc(jobId).update({
      'description': description,
      'price': price,
      'urgency': urgency,
    }).timeout(_writeTimeout);
  }

  Future<bool> hasAcceptedJob(String workerId) async {
    final snapshot = await _db
        .collection('jobs')
        .where('acceptedWorkerId', isEqualTo: workerId)
        .where('status', isEqualTo: 'accepted')
        .limit(1)
        .get()
        .timeout(_readTimeout);
    return snapshot.docs.isNotEmpty;
  }

  Future<String> createJob({
    required String customerId,
    required String trade,
    required String description,
    required String urgency,
    required double price,
    required GeoPoint location,
  }) async {
    // 1. Query "workers" collection where trade matches job's trade
    final workersSnapshot = await _db
        .collection('workers')
        .where('trade', isEqualTo: trade)
        .get()
        .timeout(_readTimeout);

    final List<Map<String, dynamic>> workersWithDist = [];

    // 2. Compute distance from each worker's GeoPoint using Haversine
    for (final doc in workersSnapshot.docs) {
      final data = doc.data();
      final workerLoc = data['location'] as GeoPoint?;
      if (workerLoc != null) {
        final dist = calculateHaversineDistance(location, workerLoc);
        workersWithDist.add({
          'uid': doc.id,
          'distance': dist,
        });
      }
    }

    // 3. Sort by distance, take closest 5
    workersWithDist.sort((a, b) =>
        (a['distance'] as double).compareTo(b['distance'] as double));
    final closest5WorkerIds =
        workersWithDist.take(5).map((w) => w['uid'] as String).toList();

    // 4. Write matched worker UIDs into matchedWorkers array field
    print('createJob: matchedWorkers=$closest5WorkerIds (${closest5WorkerIds.length} workers)');
    final docRef = await _db.collection('jobs').add({
      'customerId': customerId,
      'trade': trade,
      'description': description,
      'urgency': urgency,
      'price': price,
      'location': location,
      'status': 'open',
      'matchedWorkers': closest5WorkerIds,
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(_writeTimeout);
    return docRef.id;
  }

  Future<void> acceptJob({
    required String jobId,
    required String workerId,
  }) async {
    await _db.collection('jobs').doc(jobId).update({
      'status': 'accepted',
      'acceptedWorkerId': workerId,
    }).timeout(_writeTimeout);
  }

  Future<void> createOffer({
    required String jobId,
    required String workerId,
    required double offeredPrice,
    required String note,
  }) async {
    await _db.collection('jobs').doc(jobId).collection('offers').add({
      'workerId': workerId,
      'offeredPrice': offeredPrice,
      'note': note,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(_writeTimeout);
  }

  Stream<QuerySnapshot> getOffersStream(String jobId) {
    return _db
        .collection('jobs')
        .doc(jobId)
        .collection('offers')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateOfferStatus({
    required String jobId,
    required String offerId,
    required String status,
  }) async {
    await _db
        .collection('jobs')
        .doc(jobId)
        .collection('offers')
        .doc(offerId)
        .update({'status': status})
        .timeout(_writeTimeout);
  }

  Future<void> acceptOffer({
    required String jobId,
    required String offerId,
    required String workerId,
    required double offeredPrice,
  }) async {
    final batch = _db.batch();
    
    final jobRef = _db.collection('jobs').doc(jobId);
    batch.update(jobRef, {
      'status': 'accepted',
      'acceptedWorkerId': workerId,
      'price': offeredPrice,
    });
    
    final offerRef = jobRef.collection('offers').doc(offerId);
    batch.update(offerRef, {
      'status': 'accepted',
    });
    
    await batch.commit().timeout(_writeTimeout);
  }

  Future<void> sendMessage({
    required String jobId,
    required String senderId,
    required String text,
  }) async {
    await _db.collection('jobs').doc(jobId).collection('messages').add({
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    }).timeout(_writeTimeout);
  }

  Stream<QuerySnapshot> getMessagesStream(String jobId) {
    return _db
        .collection('jobs')
        .doc(jobId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Stream<QuerySnapshot> getAcceptedJobsForWorkerStream(String workerId) {
    return _db
        .collection('jobs')
        .where('acceptedWorkerId', isEqualTo: workerId)
        .where('status', isEqualTo: 'accepted')
        .snapshots();
  }

  Future<void> completeJob(String jobId) async {
    await _db.collection('jobs').doc(jobId).update({
      'status': 'completed',
    }).timeout(_writeTimeout);
  }

  Future<void> submitRating({
    required String jobId,
    required String raterId,
    required String ratedUserId,
    required int stars,
    String? comment,
  }) async {
    await _db.collection('ratings').doc('${jobId}_$raterId').set({
      'jobId': jobId,
      'raterId': raterId,
      'ratedUserId': ratedUserId,
      'stars': stars,
      'comment': comment ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(_writeTimeout);
  }

  Future<Map<String, dynamic>> getWorkerRatingStats(String workerId) async {
    final snapshot = await _db
        .collection('ratings')
        .where('ratedUserId', isEqualTo: workerId)
        .get()
        .timeout(_readTimeout);

    if (snapshot.docs.isEmpty) {
      return {'average': 0.0, 'count': 0};
    }

    double total = 0;
    for (final doc in snapshot.docs) {
      total += (doc.data()['stars'] as num).toDouble();
    }

    return {
      'average': total / snapshot.docs.length,
      'count': snapshot.docs.length,
    };
  }

  Stream<QuerySnapshot> getCompletedJobsForWorkerStream(String workerId) {
    return _db
        .collection('jobs')
        .where('acceptedWorkerId', isEqualTo: workerId)
        .where('status', isEqualTo: 'completed')
        .snapshots();
  }

  Future<bool> hasUserRatedJob(String jobId, String userId) async {
    final doc = await _db.collection('ratings').doc('${jobId}_$userId').get().timeout(_readTimeout);
    return doc.exists;
  }

  Future<Map<String, dynamic>?> getRatingForJob(String jobId, String userId) async {
    final doc = await _db.collection('ratings').doc('${jobId}_$userId').get().timeout(_readTimeout);
    if (!doc.exists) return null;
    return doc.data();
  }

  Future<List<String>> getSavedWorkers(String customerUid) async {
    final doc = await _db.collection('users').doc(customerUid).get().timeout(_readTimeout);
    final data = doc.data();
    if (data == null) return [];
    final saved = data['savedWorkers'];
    if (saved is List) return saved.whereType<String>().toList();
    return [];
  }

  Future<void> addSavedWorker(String customerUid, String workerUid) async {
    await _db.collection('users').doc(customerUid).update({
      'savedWorkers': FieldValue.arrayUnion([workerUid]),
    }).timeout(_writeTimeout);
  }

  Future<void> removeSavedWorker(String customerUid, String workerUid) async {
    await _db.collection('users').doc(customerUid).update({
      'savedWorkers': FieldValue.arrayRemove([workerUid]),
    }).timeout(_writeTimeout);
  }

  Future<bool> isWorkerSaved(String customerUid, String workerUid) async {
    final saved = await getSavedWorkers(customerUid);
    return saved.contains(workerUid);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data).timeout(_writeTimeout);
  }

  Future<void> updateWorkerProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('workers').doc(uid).update(data).timeout(_writeTimeout);
  }

  Stream<QuerySnapshot> getAllWorkersStream({String? trade}) {
    Query query = _db.collection('workers');
    if (trade != null && trade.isNotEmpty) {
      query = query.where('trade', isEqualTo: trade);
    }
    return query.snapshots().map((snapshot) {
      print('getAllWorkersStream: returned ${snapshot.docs.length} workers${trade != null ? ' (filtered by trade: $trade)' : ' (all trades)'}');
      return snapshot;
    });
  }
}
