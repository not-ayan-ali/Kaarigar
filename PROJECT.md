# Project Brief

## App Name
Kaarigar

## Description
Kaarigar is a robust Flutter and Firebase application designed to seamlessly connect customers in need of reliable informal labor—such as electricians, plumbers, tailors, AC technicians, and carpenters—with nearby verified workers. The platform facilitates location-based discovery, instant booking, secure communication, and transparent ratings to ensure high-quality service delivery and trust within the local gig economy.

## Tech Stack
- **Frontend / Mobile:** Flutter (Dart)
- **Backend / Services:** Firebase
  - Firebase Authentication
  - Cloud Firestore
  - Firebase Cloud Messaging (FCM)

## Customer Map Screen
- **File:** `lib/screens/customer/map_screen.dart`
- **Purpose:** Allows customers to discover nearby workers on an interactive map.
- **Implementation:**
  - **Map Library:** Uses `flutter_map` for map rendering.
  - **Markers:** Displays worker locations as custom markers (with trade-specific icons) and the customer's current location as a centered blue dot marker.
  - **Features:** Includes basic marker clustering via `flutter_map_marker_cluster`, filtering by trade via a dropdown menu, and tapping a worker marker reveals a bottom sheet with worker details and actions (View Profile, Message).
  - **Dark Mode:** Respects dark mode by switching to CartoDB dark tiles in dark mode, and standard OSM tiles in light mode. 
  - **Usage:** Adheres to OSM usage policy by including a proper `userAgentPackageName`.
- **Dependencies:** Added `flutter_map` (v8.3.1) and `flutter_map_marker_cluster` (v8.2.2).

## Decisions Log
- **App Rename:** Renamed the app from "HandyMatch" to "Kaarigar" across all user-facing surfaces — Android app label, iOS display name, MaterialApp title, home screen titles, localization ARB files (en/ur), and generated l10n classes. The Dart package name (`com.handymatch.handymatch`) and Firebase project ID were left unchanged.
- **Project Scaffolding:** Initialized Flutter project structure with modular folders (`lib/models`, `lib/screens/auth`, `lib/screens/customer`, `lib/screens/worker`, `lib/screens/chat`, `lib/services`, `lib/widgets`) and placeholder screens for base navigation and compile verification.
- **Auth Flow (Email/Password):** Built complete auth flow.
  - `lib/screens/auth/welcome_screen.dart` — Welcome screen with two role-selection buttons ("I need a worker" / "I am a worker").
  - `lib/screens/auth/auth_screen.dart` — Email/password signup and login form; accepts the selected role on signup; on login, reads the role from Firestore.
  - `lib/services/auth_service.dart` — Wraps Firebase Authentication (createUserWithEmailAndPassword, signInWithEmailAndPassword, authStateChanges).
  - `lib/services/firestore_service.dart` — Wraps Firestore; stores user role in `users/{uid}` with fields `email`, `role`, `createdAt`.
  - `lib/main.dart` — `AuthGate` widget listens to auth state; if logged in, fetches role from Firestore and routes to `CustomerHomeScreen` or `WorkerHomeScreen`; otherwise shows `WelcomeScreen`.
  - `CustomerHomeScreen` and `WorkerHomeScreen` accept `uid` parameter for future data binding.
- **Worker Profile Screen:** Built `WorkerProfileScreen` with fields (name, trade dropdown, service area, price min/max, phone number prefilled from auth). Location is fetched via `geolocator` and saved as a `GeoPoint`. Profile is saved to `workers/{uid}` collection. After saving, a confirmation dialog is shown and the user is routed to `WorkerHomeScreen`. The `AuthGate` now checks `hasWorkerProfile` — if no profile exists, it shows `WorkerProfileScreen` instead of `WorkerHomeScreen`.
- **Client-Side Worker Matching:** Skipped Cloud Functions / Firebase Blaze plan since deploying Cloud Functions requires a credit card and Blaze plan upgrade. Implemented worker matching entirely client-side in Flutter (Dart) using a Haversine formula. When a customer posts a job, Flutter queries workers matching the job's trade, computes Haversine distances in Dart, selects the closest 5 workers, and writes their UIDs into a `matchedWorkers` array field on the job document. The customer sees a "Notifying Nearby Workers" screen listing the matched workers, and workers query jobs where `matchedWorkers` contains their UID. The Firestore free (Spark) tier completely covers this functionality without needing paid Cloud Functions.

## Firestore Schema

### `users/{uid}`
| Field          | Type            | Description                              |
|----------------|-----------------|------------------------------------------|
| `email`        | `string`        | User's email address                     |
| `role`         | `string`        | `"customer"` or `"worker"`               |
| `savedWorkers` | `array<string>` | UIDs of workers the customer has favorited |
| `createdAt`    | `Timestamp`     | Server-side timestamp on creation        |

### `workers/{uid}`
| Field         | Type      | Description                           |
|---------------|-----------|---------------------------------------|
| `name`        | `string`  | Worker's full name                    |
| `trade`       | `string`  | One of: electrician, plumber, tailor, AC technician, carpenter |
| `serviceArea` | `string`  | Plain-text service area description   |
| `priceMin`    | `number`  | Minimum price                         |
| `priceMax`    | `number`  | Maximum price                         |
| `phoneNumber` | `string`  | Worker's contact phone number         |
| `location`    | `GeoPoint`| Device lat/lng acquired via geolocator|
| `createdAt`   | `Timestamp`| Server-side timestamp on creation    |

### `jobs/{jobId}`
| Field        | Type       | Description                                  |
|--------------|------------|----------------------------------------------|
| `customerId` | `string`   | UID of the customer who posted the job       |
| `trade`      | `string`   | One of: electrician, plumber, tailor, AC technician, carpenter |
| `description`| `string`   | Short description of the job                 |
| `urgency`    | `string`   | "Now" or "Scheduled"                         |
| `price`      | `number`   | Price agreed for the job (set by customer on posting) |
| `location`   | `GeoPoint` | Device lat/lng acquired via geolocator       |
| `status`     | `string`   | Always "open" on creation                    |
| `matchedWorkers` | `array<string>` | UIDs of top 5 closest matched workers       |
| `createdAt`  | `Timestamp`| Server-side timestamp on creation            |
| `acceptedWorkerId` | `string` | UID of the worker who accepted (set on accept) |

## Job Lifecycle

1. **Customer posts a job** via `PostJobScreen` → `createJob()` queries workers matching `trade`, computes Haversine distance in Dart, takes top 5 closest workers, and saves to `jobs/{jobId}` with `status: "open"` and `matchedWorkers: [uid1, uid2, ...]`.
2. **Customer sees `WaitingScreen` ("Notifying Nearby Workers")** which subscribes to `jobs/{jobId}` via `StreamBuilder`. While `status == "open"`, it lists the matched workers being notified and their distances.
3. **Worker sees the job** in `WorkerJobFeedScreen` — queries `jobs` where `matchedWorkers` array contains their UID, ordered/filtered for `status == "open"`. Each card shows description, urgency, and Haversine distance from the worker's stored location.
4. **Worker taps Accept** → `acceptJob()` updates the job doc: `status: "accepted"` and `acceptedWorkerId: workerId`.
5. **`WaitingScreen` reacts** — the `StreamBuilder` sees `status == "accepted"` and switches to the "Job In Progress" view.
6. **CustomerHomeScreen** lists all the customer's jobs (open + accepted) with visible status badges. Accepted jobs have a "View Details" button that reopens the `WaitingScreen` in its in-progress state.

## Firebase Cloud Functions Setup & Deployment

### Prerequisites
1. **Node.js**: Ensure Node.js (version 18 is recommended/required as per `package.json`) is installed on your local machine.
2. **Firebase CLI**: Install the Firebase command-line tools globally if you haven't already:
   ```bash
   npm install -g firebase-tools
   ```

### Setup Steps
1. **Authenticate Firebase CLI**:
   Run the login command and log into the Google account associated with your Firebase project:
   ```bash
   firebase login
   ```
2. **Select the Project**:
   Select the target Firebase project (e.g., `kaarigar-2`):
   ```bash
   firebase use kaarigar-2
   ```
3. **Install Dependencies**:
   Navigate into the `functions` directory and install the required Node.js dependencies:
   ```bash
   cd functions
   npm install
   ```

### Deployment Command
To deploy the Firebase Cloud Functions, run the following command from the root of the project:
```bash
firebase deploy --only functions
```
Alternatively, you can run the deploy script from within the `functions` directory:
```bash
cd functions
npm run deploy
```

### Setup Notes for FCM Integration
For the Firebase Cloud Function to successfully notify workers:
- Workers must save their FCM registration token inside their profile document at `workers/{uid}` in a field named `fcmToken` (string).
- The function queries workers matching the job's trade, computes their Haversine distance, and sends FCM notifications to the closest 5 workers who have a valid `fcmToken`.

### `jobs/{jobId}/messages/{messageId}`
| Field      | Type       | Description                         |
|------------|------------|-------------------------------------|
| `senderId` | `string`   | UID of the message sender           |
| `text`     | `string`   | Message body text                   |
| `timestamp`| `Timestamp`| Server-side timestamp on send       |

Messages are stored as a subcollection under each job document. The chat screen uses a `StreamBuilder` on this subcollection (ordered by `timestamp` ascending) to display messages in real time. Each message bubble is aligned right for the current user and left for the other party.

### `jobs/{jobId}/offers/{offerId}`
| Field          | Type       | Description                                |
|----------------|------------|--------------------------------------------|
| `workerId`     | `string`   | UID of the worker who made the offer       |
| `offeredPrice` | `number`   | The price offered                          |
| `note`         | `string`   | Optional note                              |
| `status`       | `string`   | "pending", "accepted", or "rejected"       |
| `createdAt`    | `Timestamp`| Server-side timestamp on creation          |

### `ratings/{docId}` (doc ID format: `{jobId}_{raterId}`)
| Field         | Type       | Description                              |
|---------------|------------|------------------------------------------|
| `jobId`       | `string`   | ID of the job being rated                |
| `raterId`     | `string`   | UID of the user who submitted the rating |
| `ratedUserId` | `string`   | UID of the user being rated              |
| `stars`       | `number`   | Rating 1-5                               |
| `comment`     | `string`   | Optional written feedback                |
| `createdAt`   | `Timestamp`| Server-side timestamp on submission      |

Each job can have up to two ratings — one from the customer (rating the worker) and one from the worker (rating the customer). Rating submissions are idempotent: the document ID is `{jobId}_{raterId}`, so each user can only rate a given job once.

## Job Lifecycle (updated)

1. **Customer posts a job** via `PostJobScreen` → `createJob()` queries workers matching `trade`, computes Haversine distance in Dart, takes top 5 closest workers, and saves to `jobs/{jobId}` with `status: "open"` and `matchedWorkers: [uid1, uid2, ...]`.
2. **Customer sees `WaitingScreen` ("Notifying Nearby Workers")** which subscribes to `jobs/{jobId}` via `StreamBuilder`. While `status == "open"`, it lists the matched workers being notified and their distances.
3. **Worker sees the job** in `WorkerJobFeedScreen` — queries `jobs` where `matchedWorkers` array contains their UID, filtered for `status == "open"`. Each card shows description, urgency, and Haversine distance from the worker's stored location.
4. **Worker taps Accept** → `acceptJob()` updates the job doc: `status: "accepted"` and `acceptedWorkerId: workerId`.
5. **`WaitingScreen` reacts** — the `StreamBuilder` sees `status == "accepted"` and switches to the "Job In Progress" view, which now includes "Mark Complete" and "Chat with Worker" buttons.
6. **CustomerHomeScreen** lists all the customer's jobs (open + accepted + completed) with visible status badges. Accepted and completed jobs have a "View Details" button that reopens the `WaitingScreen`.
7. **Customer taps "Mark Complete"** → `completeJob()` updates the job to `status: "completed"`, then navigates the customer to `RatingScreen` to rate the worker (1-5 stars + optional comment). Ratings are saved to `ratings/{jobId}_{raterId}`.
8. **Worker sees the completed job** in `WorkerHomeScreen`'s "Completed" section and can tap "Rate" to rate the customer via `RatingScreen`. Once rated, the button is replaced with a "Rated" label.
9. **WorkerHomeScreen** displays the worker's average rating and total completed jobs count from the `ratings` collection in a banner below the job panels.

---

## Design System

All visual constants are defined in `lib/constants/app_theme.dart`. Use these imports in any screen:
```dart
import '../../constants/app_theme.dart';
```

### Color Palette

| Token              | Hex        | Usage                              |
|--------------------|------------|-------------------------------------|
| `AppColors.primary`   | `#1565C0`  | Primary buttons, app bar, links     |
| `AppColors.accent`    | `#FF8F00`  | Urgency badges, highlights          |
| `AppColors.success`   | `#2E7D32`  | "Accepted"/"Completed" statuses     |
| `AppColors.error`     | `#D32F2F`  | Validation errors, error states     |
| `AppColors.background`| `#F5F5F5`  | Scaffold background                 |
| `AppColors.surface`   | `#FFFFFF`  | Cards, input fields                 |
| `AppColors.onSurface` | `#212121`  | Primary body text                   |
| `AppColors.onSurfaceVariant` | `#757575` | Secondary/caption text       |
| `AppColors.starActive`| `#FFB300`  | Active rating stars                 |
| `AppColors.divider`   | `#E0E0E0`  | Borders, dividers                   |

### Spacing Scale (`AppSpacing`)

| Token        | Value | Usage                     |
|--------------|-------|---------------------------|
| `xs`         | 4px   | Tiny gaps, icon padding   |
| `sm`         | 8px   | Small vertical gaps       |
| `md`         | 16px  | Default padding, margins  |
| `lg`         | 24px  | Section spacing, CTAs     |
| `xl`         | 32px  | Large section breaks      |

### Corner Radii (`AppRadius`)

| Token  | Value | Usage                      |
|--------|-------|----------------------------|
| `xs`   | 4px   | Skeleton loaders           |
| `sm`   | 8px   | Buttons, input fields, chips |
| `md`   | 12px  | Cards                      |
| `lg`   | 16px  | Chat bubbles, dialogs      |
| `full` | 50px  | Circular avatars           |

### Typography (inline `TextStyle` conventions)

| Role        | Size | Weight     | Color               |
|-------------|------|------------|---------------------|
| Heading     | 22   | `bold`     | `AppColors.onSurface` |
| Subheading  | 18   | `w600`     | `AppColors.onSurface` |
| Body        | 16   | `normal`   | `AppColors.onSurface` |
| Body emph.  | 16   | `w500`     | `AppColors.onSurface` |
| Caption     | 14   | `normal`   | `AppColors.onSurfaceVariant` |
| Small badge | 12-13| `w500/w600`| varies by context    |

### Trade Icons

| Trade          | Icon              |
|----------------|-------------------|
| `electrician`  | `Icons.bolt`      |
| `plumber`      | `Icons.plumbing`  |
| `tailor`       | `Icons.content_cut` |
| `AC technician`| `Icons.ac_unit`   |
| `carpenter`    | `Icons.handyman`  |

Helper `tradeIcons[trade]` returns the icon data; `capitalize(trade)` formats display text.

## Dark Mode Support

Full dark mode support was added. The app defines both a light and dark `ColorScheme` using the same primary/accent colors. `ThemeMode` defaults to **System**, respecting the device theme. The user can switch between Light, Dark, and System via the **Settings** screen (accessible from the app bar gear icon in both Customer and Worker homes). The choice is persisted locally via `shared_preferences`.

### Dark Color Palette (additional to light)

| Token              | Hex        | Usage                              |
|--------------------|------------|-------------------------------------|
| `AppColors.darkBackground` | `#121212` | Scaffold background (dark) |
| `AppColors.darkSurface`    | `#1E1E1E` | Cards, input fields (dark) |
| `AppColors.darkOnSurface`  | `#E0E0E0` | Primary body text (dark)   |
| `AppColors.darkOnSurfaceVariant` | `#9E9E9E` | Secondary/caption text (dark) |
| `AppColors.darkDivider`    | `#383838` | Borders, dividers (dark)   |
| `AppColors.darkChatBubbleMine`  | `#1A3A5C` | My chat bubble (dark) |
| `AppColors.darkChatBubbleOther` | `#2C2C2C` | Other chat bubble (dark) |
| `AppColors.darkSkeleton`   | `#2C2C2C` | Skeleton placeholders (dark) |
| `AppColors.darkInputFill`  | `#2C2C2C` | Text field fill (dark) |

Primary (`#1565C0`), accent (`#FF8F00`), success (`#2E7D32`), error (`#D32F2F`), and star-active (`#FFB300`) are shared between both themes.

### Theme Service

- **File:** `lib/services/theme_service.dart`
- Singleton `ChangeNotifier` that loads the persisted `ThemeMode` from `SharedPreferences` on startup and notifies listeners on change.
- Used in `main.dart` to drive `themeMode` on `MaterialApp`.

### Settings Screen

- **File:** `lib/screens/settings/settings_screen.dart`
- Radio list with three options: System Default, Light, Dark.
- Uses `ThemeService.instance.setThemeMode()` to persist the choice.

### Theming Convention

All screen widgets should prefer `context.onSurfaceVariant` / `context.onSurface` / `context.surface` / `context.background` / `context.divider` (via the `ThemeColorsX` extension on `BuildContext` defined in `app_theme.dart`) instead of raw `AppColors` constants, so that colors automatically adapt to the current brightness.

---

### Loading / Empty State Convention

- **Empty states**: Icon inside a circular tinted container → heading → caption text.
- **Loading**: Skeleton cards (for lists) or centered spinner + label ("Finding workers near you...", "Loading messages...").
- **Error**: Error icon + message text + optional Retry button.

## Localized String Keys
- `appTitle`
- `locationRequiredError`
- `invalidPriceError`
- `profileCreated`
- `goToHome`
- `failedToSaveProfile`
- `createWorkerProfile`
- `saveProfile`
- `failedToLoadProfile`
- `jobAccepted`
- `failedToAcceptJob`
- `findingWorkersNearYou`
- `workerProfileNotFound`
- `errorText`
- `accept`
- `noOpenJobsRightNow`
- `couldNotLoadRatings`
- `noJobsAcceptedYet`
- `inProgress`
- `completed`
- `rated`
- `rate`
- `chat`
- `ratingSubmitted`
- `failedToSubmitRating`
- `submitRating`
- `settings`
- `appTheme`
- `systemDefault`
- `followDeviceTheme`
- `light`
- `alwaysUseLightMode`
- `dark`
- `alwaysUseDarkMode`
- `failedToCompleteJob`
- `jobPosted`
- `loadingJobDetails`
- `somethingWentWrong`
- `jobInProgress`
- `chatWithWorker`
- `markComplete`
- `backToHome`
- `jobCompleted`
- `notifyingNearbyWorkers`
- `loadingWorkerDetails`
- `couldNotLoadWorkerDetails`
- `noWorkerDetailsFound`
- `findingNearbyWorkers`
- `seedDemoData`
- `back`
- `postAJob`
- `urgency`
- `now`
- `scheduled`
- `postJob`
- `errorLoadingJobs`
- `viewDetails`
- `postANewJob`
- `noActiveJobs`
- `failedToSendMessages`
- `loadingMessages`
- `errorLoadingMessages`
- `noMessagesYet`
- `iNeedAWorker`
- `iAmAWorker`
- `signInFailed`
- `noRoleFound`
- `signUpFailed`
- `somethingWentWrongGeneric`
- `loading`
- `loadingYourProfile`
- `couldNotLoadYourProfile`
- `checkingProfile`
- `noRoleAssigned`
- `retry`
- `language`
- `english`
- `urdu`
- `findTrustedWorkersNearYou`

## Onboarding Flow

- **File:** `lib/screens/onboarding/onboarding_screen.dart`
- A swipeable 4-slide full-screen onboarding shown only on first launch (checked via `shared_preferences` flag `hasSeenOnboarding`).
- Each slide has a circular icon, headline, and description covering: what the app does, how to post a job, how workers get matched, and how ratings/trust scores work.
- Includes a "Skip" button (top-right) and a "Get Started" button on the last slide.
- On first launch, completing onboarding sets `hasSeenOnboarding = true` and routes to `WelcomeScreen`.
- Returning users can replay onboarding anytime via **Settings → How it works** (pushes the same `OnboardingScreen` without modifying the flag).

## Earnings / Analytics Screen Data Source (Worker)

- **File:** `lib/screens/worker/earnings_screen.dart`
- **Query:** `FirestoreService.getCompletedJobsForWorkerStream(uid)` — streams all `jobs` where `acceptedWorkerId == uid` AND `status == "completed"`.
- **Price field:** Uses the `price` field on each job document (set by the customer at job posting time).
- **Earnings by month:** Parses `createdAt` (Timestamp) from each completed job, groups by `YYYY-MM`, sums the `price` values per group, and renders a `fl_chart` `BarChart` with month labels on the x-axis and total earnings on the y-axis.
- **Trade breakdown:** Groups completed jobs by the `trade` field on the job document. Only shown when jobs span more than one distinct trade category. Each trade row shows the trade icon, job count, and total earnings.
- **Summary cards:** Three cards in a row — Completed Jobs count, Total Earnings (sum of all `price`), and Average earnings per job.
- **Empty state:** Shown when the stream returns zero completed jobs. Displays a `money_off` icon inside a tinted circular container, a "No earnings yet" heading, and a caption "Complete jobs to see your earnings."
- **Error state:** Shows error icon + "Could not load ratings" message (reuses the `couldNotLoadRatings` l10n key).

## Customer History Screen Data Source

- **File:** `lib/screens/customer/customer_history_screen.dart`
- **Layout:** `TabBar` with two tabs — "Past Jobs" and "Saved Workers" — inside a `DefaultTabController` / `TabBarView`.
- **Past Jobs tab:**
  - **Query:** `FirestoreService.getCustomerJobsStream(uid)` — streams all jobs where `customerId == uid`. Filtered client-side to `status == "completed"`.
  - **Worker lookup:** For each completed job, fetches `workers/{acceptedWorkerId}` to get the worker's name and trade.
  - **Rating lookup:** For each job, reads `ratings/{jobId}_{customerUid}` to display the customer's star rating.
  - **Tap:** Navigates to `WaitingScreen(uid, jobId)` which shows the "Job Completed" view.
  - **Empty state:** History icon in tinted circle + "No completed jobs" heading + caption.
- **Saved Workers tab:**
  - **Query:** `FirestoreService.getSavedWorkers(uid)` — reads the `savedWorkers` array from `users/{uid}`.
  - **Profile lookup:** Fetches each saved worker UID from `workers/{uid}` via `getWorkersByIds()`.
  - **Actions per card:** "Rebook" (navigates to `PostJobScreen` with `initialTrade` pre-set), "View" (opens a modal bottom sheet with worker's name, trade, service area, phone, price range, and a "Rebook" CTA), and a filled heart button to remove from saved.
  - **Empty state:** Heart icon in tinted circle + "No saved workers" heading + caption instructing the user to tap the heart icon.
- **Save/unsave action:** `_FavoriteButton` widget in `WaitingScreen` worker cards toggles `savedWorkers` via `FieldValue.arrayUnion` / `arrayRemove`. Initial saved state is checked via `isWorkerSaved()`. The heart icon fills (red) when saved and outline (grey) when not.

## Google Sign-In Auth

Google Sign-In was added as an additional auth option alongside the existing email/password flow.

### Changes Made

- **`pubspec.yaml`:** Added `google_sign_in: ^6.2.2` dependency.
- **`lib/services/auth_service.dart`:** Added `signInWithGoogle()` method which uses `GoogleSignIn` to obtain an authentication token and creates a `GoogleAuthProvider.credential` to sign in via `FirebaseAuth.signInWithCredential`. The `signOut()` method now also calls `_googleSignIn.signOut()` to prevent automatic re-authentication.
- **`lib/screens/auth/auth_screen.dart`:** Added "Sign in with Google" `OutlinedButton.icon` below a horizontal `Divider` with "or" label on both the Login and Sign Up tabs.
- **Localization (`l10n/app_en.arb`, `l10n/app_ur.arb`):** Added four new keys: `signInWithGoogle`, `googleSignInFailed`, `accountExistsWithDifferentCredential`, `googleSignInCancelled`.

### Google Sign-In Flow

1. User selects a role on `WelcomeScreen` ("I need a worker" / "I am a worker"), which passes `selectedRole` to `AuthScreen`.
2. On `AuthScreen`, user taps "Sign in with Google" in either Login or Sign Up mode.
3. `AuthService.signInWithGoogle()` launches the platform Google sign-in sheet.
4. After successful Google authentication, `AuthScreen._handleGoogleSignIn()` checks whether a `users/{uid}` document already exists in Firestore:
   - **Document exists** → reads the stored role and navigates to the appropriate home screen (login flow).
   - **Document does not exist** → creates `users/{uid}` with `email`, `role` (from `selectedRole`), and `createdAt` (server timestamp), then navigates to `WorkerProfileScreen` (if role is `worker`) or home screen (if role is `customer`). This mirrors the email signup behavior exactly.

### Error Handling

- **`account-exists-with-different-credential`:** When a user tries Google sign-in with an email that already has a password-based Firebase Auth account, Firebase throws this error. The app catches it in `_handleGoogleSignIn()` and shows a 5-second SnackBar with the localized `accountExistsWithDifferentCredential` message instead of crashing. The user is instructed to sign in with their email and password.
- **Cancelled sign-in:** If the user dismisses the Google sign-in sheet, the generic `Exception` message containing "cancelled" is caught and a brief `googleSignInCancelled` SnackBar is shown.
- **Other FirebaseAuthExceptions:** Any other Firebase Auth error (network, invalid credential, etc.) shows the error message in a SnackBar.

---

## Navigation Structure

The application uses a persistent `BottomNavigationBar` to navigate between main features, maintaining state across tabs via `IndexedStack`.

### Customer Tab Structure
- **Home**: `CustomerHomeScreen` — Displays active jobs, status updates, and "Post a New Job" button.
- **History**: `HistoryScreen` — Displays past completed jobs and saved worker profiles.
- **Chat**: `ChatListScreen` — List of all active/past job-related conversations.
- **Profile**: `ProfileScreen` — User profile details, settings, and account management.

### Worker Tab Structure
- **Home**: `WorkerJobFeedScreen` — Feed of new/open jobs matching the worker's trade.
- **Earnings**: `EarningsScreen` — Analytics showing job earnings, completion counts, and rating summary.
- **Chat**: `ChatListScreen` — List of all active/past job-related conversations.
- **Profile**: `ProfileScreen` — Worker profile details, service area, pricing, and account management.

---

## Profile Tab

### Location
- **Profile screen**: `lib/screens/profile/profile_screen.dart` — `ProfileScreen(uid, role)`
- **Edit Profile screen**: `lib/screens/profile/edit_profile_screen.dart` — `EditProfileScreen(uid, role)`

### Behavior
The Profile tab is shared by both customer and worker roles (the fourth tab in `BottomNavigationBar`). It replaces the previous `Center(child: Text('Profile'))` placeholder in `lib/widgets/app_shell.dart`.

### Profile Header
- **Avatar**: A `CircleAvatar` with the first letter of the user's name on a primary‑color background. No photo upload is implemented.
- **Customer**: Name (from `users/{uid}.name` or derived from the email local‑part), role label "a Customer", phone number (if set).
- **Worker**: Name, trade chip (icon + label), role label "a Worker", phone number — all loaded from `workers/{uid}`.
- **Worker stats row**: Three inline chips below the header showing:
  - Rating average (from `getWorkerRatingStats` — queries `ratings` where `ratedUserId == uid`), or "No ratings yet".
  - Review count (singular/plural via l10n keys `reviewCount` / `reviewCountPlural`).
  - Completed job count (from `getCompletedJobsForWorkerStream` — queries `jobs` where `acceptedWorkerId == uid` and `status == "completed"`).
  - Data is reused from the existing worker earnings/rating queries, not re‑queried.

### Edit Profile
Tapping the "Edit Profile" card pushes `EditProfileScreen`. The edit form:
- **Customer**: Editable fields — name (`fullName`), phone number. Saved to `users/{uid}` via `updateUserProfile()`.
- **Worker**: Editable fields — name, phone number, trade (dropdown with trade icons), price min / price max (side‑by‑side). Saved to `workers/{uid}` via `updateWorkerProfile()`.
- Validation: name and phone are required (uses existing l10n keys `enterName`, `enterPhone`).
- On success: shows "Profile updated successfully" SnackBar and pops back.

### Theme Toggle
- `RadioListTile` group inside a card section labeled "App Theme".
- Three options: System Default, Light, Dark.
- Uses `ThemeService.instance.setThemeMode()` (persisted via `shared_preferences`).
- **Moved here from** `lib/screens/settings/settings_screen.dart` (the old Settings screen is kept, but the canonical location is now the Profile tab).

### Language Toggle
- `RadioListTile` group inside a card section labeled "Language".
- Two options: English, Urdu.
- Uses `LocaleService.instance.setLocale()` (persisted via `shared_preferences`).
- **Moved here from** `lib/screens/settings/settings_screen.dart`.

### How It Works
- A "How it works" card at the bottom pushes `OnboardingScreen` (no‑flag mode — the `onComplete` callback is omitted so it just pops back instead of setting `hasSeenOnboarding`).
- **Moved here from** `lib/screens/settings/settings_screen.dart`.

### Sign Out
- A red `OutlinedButton.icon` at the bottom.
- Tapping shows an `AlertDialog` with "Are you sure you want to sign out?" confirmation.
- On confirm, calls `AuthService().signOut()` which signs out both Firebase Auth and Google Sign‑In.

### Localization Keys Used
All strings use existing l10n keys (`profile`, `editProfile`, `signOut`, `signOutConfirm`, `cancel`, `saveChanges`, `profileUpdated`, `noRatingsYet`, `fullName`, `phoneNumber`, `trade`, `priceMin`, `priceMax`, `appTheme`, `systemDefault`, `light`, `dark`, `language`, `english`, `urdu`, `howItWorks`, `customerRole`, `workerRole`, `reviewCount`, `reviewCountPlural`, `jobsCompleted`, `jobsCompletedPlural`, `enterName`, `enterPhone`, `errorText`, etc.). No new ARB keys were added.

---

## Profile Screen

- **File:** `lib/screens/profile/profile_screen.dart`
- **Shared widget** used for both customer and worker roles via `AppShell`.
- **Data loading:**
  - Reads `users/{uid}` for basic user info (email, role, name, phone).
  - For workers: additionally reads `workers/{uid}` (name, trade, phone, price range) and queries `ratings` collection via `getWorkerRatingStats(uid)` for average rating and review count. Completed job count is fetched from `jobs` where `acceptedWorkerId == uid AND status == "completed"`.
- **Profile header:** CircleAvatar with initials (derived from name), display name, role chip (`customerRole`/`workerRole`), phone number row.
- **Worker-only section:** Trade label + icon, star rating row (5 stars + average or "No ratings yet"), completed jobs count (uses `jobsCompleted`/`jobsCompletedPlural` l10n keys).
- **Edit:** AppBar edit button opens a modal bottom sheet (`_EditProfileSheet`) with name and phone fields for both roles; workers additionally see trade dropdown and price min/max fields. Saves via `updateWorkerProfile()` or `updateUserProfile()` on FirestoreService.
- **Theme toggle:** Three `RadioListTile<ThemeMode>` options (System/Light/Dark) using `ThemeService.instance` — moved here from the old Settings screen.
- **Language toggle:** Two `RadioListTile<Locale>` options (English/Urdu) using `LocaleService.instance` — moved here from the old Settings screen.
- **How it works:** ListTile that pushes `OnboardingScreen` for replaying onboarding.
- **Sign Out:** Red outlined button with confirmation `AlertDialog`. Calls `AuthService.signOut()`.
- **Error/loading/refresh:** Standard convention — spinner on load, error message + Retry button on failure, `RefreshIndicator` for pull-to-refresh. Unused `settings_screen.dart` imports were removed from `customer_home_screen.dart` and `worker_home_screen.dart`.
- **Localization keys added:** `profile`, `editProfile`, `signOut`, `signOutConfirm`, `cancel`, `saveChanges`, `profileUpdated`, `noRatingsYet`, `editName`, `editPhone`, `editTrade`, `editPriceRange`, `priceRange`.


## UI/UX Design Language (Refactor 1.0)
- **Backgrounds**: Flat solid backgrounds (#F7F8FA for light, #0F0F14 for dark). No gradients.
- **Cards**: Flat widget cards with rounded corners (16px) and subtle borders. Zero elevation/shadows.
- **Accent Pills**: Used for statuses, trades, and numbers. Rounded fully (24px). Colors: Green (#4CAF50), Orange (#FF8F00), Blue (#1E88E5), Purple (#7C4DFF).
- **Typography**: Inter font family everywhere. Clear hierarchy using AppTextStyles (display, heading, subheading, body, bodyEmph, caption, badge, label, statValue). Large numbers for stats with muted labels below.
- **Animations**: FadeTransition + SlideTransition for staggered list items, AnimatedSwitcher for tab switching, and inline SizeTransition for expandable panels like counter-offers (no dialogs).
