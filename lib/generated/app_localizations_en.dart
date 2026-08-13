// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get appTitle => 'Kaarigar';

  @override
  String get locationRequiredError =>
      'Location is required. Please enable GPS.';

  @override
  String get invalidPriceError => 'Please enter valid numbers for price.';

  @override
  String get profileCreated => 'Profile Created';

  @override
  String get goToHome => 'Go to Home';

  @override
  String failedToSaveProfile(Object error) {
    return 'Failed to save profile: $error';
  }

  @override
  String get createWorkerProfile => 'Create Worker Profile';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String failedToLoadProfile(Object error) {
    return 'Failed to load profile: $error';
  }

  @override
  String get jobAccepted => 'Job accepted!';

  @override
  String failedToAcceptJob(Object error) {
    return 'Failed to accept job: $error';
  }

  @override
  String get findingWorkersNearYou => 'Finding workers near you...';

  @override
  String get workerProfileNotFound => 'Worker profile not found';

  @override
  String errorText(Object error) {
    return 'Error: $error';
  }

  @override
  String get accept => 'Accept';

  @override
  String get noOpenJobsRightNow => 'No open jobs right now';

  @override
  String get couldNotLoadRatings => 'Could not load ratings';

  @override
  String get noJobsAcceptedYet => 'No jobs accepted yet';

  @override
  String get inProgress => 'In Progress';

  @override
  String get completed => 'Completed';

  @override
  String get rated => 'Rated';

  @override
  String get rate => 'Rate';

  @override
  String get chat => 'Chat';

  @override
  String get ratingSubmitted => 'Rating submitted!';

  @override
  String failedToSubmitRating(Object error) {
    return 'Failed to submit rating: $error';
  }

  @override
  String get submitRating => 'Submit Rating';

  @override
  String get settings => 'Settings';

  @override
  String get appTheme => 'App Theme';

  @override
  String get systemDefault => 'System Default';

  @override
  String get followDeviceTheme => 'Follow your device theme';

  @override
  String get light => 'Light';

  @override
  String get alwaysUseLightMode => 'Always use light mode';

  @override
  String get dark => 'Dark';

  @override
  String get alwaysUseDarkMode => 'Always use dark mode';

  @override
  String get failedToCompleteJob => 'Failed to complete job. Please try again.';

  @override
  String get jobPosted => 'Job Posted';

  @override
  String get loadingJobDetails => 'Loading job details...';

  @override
  String somethingWentWrong(Object error) {
    return 'Something went wrong:\n$error';
  }

  @override
  String get jobInProgress => 'Job In Progress';

  @override
  String get chatWithWorker => 'Chat with Worker';

  @override
  String get markComplete => 'Mark Complete';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get jobCompleted => 'Job Completed';

  @override
  String get notifyingNearbyWorkers => 'Notifying Nearby Workers';

  @override
  String get loadingWorkerDetails => 'Loading worker details...';

  @override
  String get couldNotLoadWorkerDetails => 'Could not load worker details.';

  @override
  String get noWorkerDetailsFound => 'No worker details found.';

  @override
  String get findingNearbyWorkers => 'Finding nearby workers...';

  @override
  String get seedDemoData => 'Seed Demo Data';

  @override
  String get back => 'Back';

  @override
  String get postAJob => 'Post a Job';

  @override
  String get urgency => 'Urgency';

  @override
  String get now => 'Now';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get postJob => 'Post Job';

  @override
  String errorLoadingJobs(Object error) {
    return 'Error loading jobs:\n$error';
  }

  @override
  String get viewDetails => 'View Details';

  @override
  String get postANewJob => 'Post a New Job';

  @override
  String get noActiveJobs => 'No active jobs';

  @override
  String get failedToSendMessages =>
      'Failed to send message. Check your connection.';

  @override
  String get loadingMessages => 'Loading messages...';

  @override
  String errorLoadingMessages(Object error) {
    return 'Error loading messages:\n$error';
  }

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get iNeedAWorker => 'I need a worker';

  @override
  String get iAmAWorker => 'I am a worker';

  @override
  String get signInFailed => 'Sign in failed. Please try again.';

  @override
  String get noRoleFound => 'No role found. Please sign up.';

  @override
  String get signUpFailed => 'Sign up failed. Please try again.';

  @override
  String somethingWentWrongGeneric(Object error) {
    return 'Something went wrong: $error';
  }

  @override
  String get loading => 'Loading...';

  @override
  String get loadingYourProfile => 'Loading your profile...';

  @override
  String get couldNotLoadYourProfile =>
      'Could not load your profile. Check your connection.';

  @override
  String get checkingProfile => 'Checking profile...';

  @override
  String get noRoleAssigned =>
      'Your account has no role assigned. Please sign up again.';

  @override
  String get retry => 'Retry';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu';

  @override
  String get findTrustedWorkersNearYou => 'Find trusted workers near you';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingTitle1 => 'Welcome to Kaarigar';

  @override
  String get onboardingDesc1 =>
      'Kaarigar connects you with nearby verified workers — electricians, plumbers, tailors, AC technicians, and carpenters.';

  @override
  String get onboardingTitle2 => 'Post a Job';

  @override
  String get onboardingDesc2 =>
      'Describe your task, pick your budget and urgency, and we\'ll match you with the best workers in your area.';

  @override
  String get onboardingTitle3 => 'Get Matched to Jobs';

  @override
  String get onboardingDesc3 =>
      'Workers receive job alerts that match their trade and location. Browse, pick, and accept jobs that fit your schedule.';

  @override
  String get onboardingTitle4 => 'Ratings & Trust';

  @override
  String get onboardingDesc4 =>
      'After every job, both sides rate each other. High ratings build trust and lead to better matches for everyone.';

  @override
  String get howItWorks => 'How it works';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get login => 'Login';

  @override
  String get signUp => 'Sign Up';

  @override
  String get dontHaveAccount => 'Don\'t have an account? Sign Up';

  @override
  String get alreadyHaveAccount => 'Already have an account? Login';

  @override
  String joiningAs(Object role) {
    return 'Joining as $role';
  }

  @override
  String get customerRole => 'a Customer';

  @override
  String get workerRole => 'a Worker';

  @override
  String get open => 'Open';

  @override
  String get tapToPostJob => 'Tap the button below to post a new job.';

  @override
  String get selectTrade => 'Select Trade';

  @override
  String get whatWorkerNeeded => 'What kind of worker do you need?';

  @override
  String get shortDescription => 'Short Description';

  @override
  String get describeWorkNeeded => 'Briefly describe the work needed';

  @override
  String get enterDescription => 'Enter a description';

  @override
  String get fetchingLocation => 'Fetching location...';

  @override
  String get locationAcquired => 'Location acquired';

  @override
  String get locationUnavailable => 'Location unavailable - enable GPS';

  @override
  String get workerAcceptedJob =>
      'A worker has accepted your job and is on the way!';

  @override
  String get jobMarkedComplete => 'This job has been marked as complete.';

  @override
  String get searchingWorkers => 'Searching for available workers nearby...';

  @override
  String get noWorkersForTrade =>
      'No workers available for this trade right now.';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHint => 'Enter your full name as it appears on ID';

  @override
  String get enterName => 'Enter your name';

  @override
  String get trade => 'Trade';

  @override
  String get serviceArea => 'Service Area';

  @override
  String get serviceAreaHint => 'e.g. Downtown, Westside, Citywide';

  @override
  String get enterServiceArea => 'Enter service area';

  @override
  String get priceMin => 'Price Min';

  @override
  String get minCharge => 'Minimum charge';

  @override
  String get priceMax => 'Price Max';

  @override
  String get maxCharge => 'Maximum charge';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get phoneHint => 'Clients will use this to contact you';

  @override
  String get enterPhone => 'Enter phone number';

  @override
  String get profileCreatedMessage =>
      'Your worker profile has been saved successfully.';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get sendMessageToStart => 'Send a message to start the conversation.';

  @override
  String get howWasExperience => 'How was your experience?';

  @override
  String get tapStarToRate => 'Tap a star to rate';

  @override
  String get shareExperience => 'Share your experience (optional)...';

  @override
  String get poor => 'Poor';

  @override
  String get fair => 'Fair';

  @override
  String get good => 'Good';

  @override
  String get veryGood => 'Very Good';

  @override
  String get excellent => 'Excellent';

  @override
  String get seedDatabase => 'Seed Database';

  @override
  String get seedDescription =>
      'This will create demo worker profiles, sample customers,\nand completed jobs with ratings in Firestore.\n\nRun this once before your live demo.';

  @override
  String get seedSuccess =>
      'Database seeded successfully!\n10 workers, 2 customers, 3 completed jobs with ratings.';

  @override
  String get seedPermissionDenied =>
      'Permission denied — seed only works via Firebase Console or CLI script (scripts/seed.dart).';

  @override
  String get seeding => 'Seeding...';

  @override
  String get seedingDatabase => 'Seeding database...';

  @override
  String get seedDatabaseBtn => 'Seed Database';

  @override
  String get requiredField => 'Required';

  @override
  String get idProofHint => 'Enter your full name as it appears on ID';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get googleSignInFailed => 'Google sign-in failed. Please try again.';

  @override
  String get accountExistsWithDifferentCredential =>
      'This email is already registered with a password. Please sign in using your email and password instead.';

  @override
  String get googleSignInCancelled => 'Google sign-in was cancelled.';

  @override
  String reviewCount(Object count) {
    return '$count review';
  }

  @override
  String reviewCountPlural(Object count) {
    return '$count reviews';
  }

  @override
  String jobsCompleted(Object count) {
    return '$count job completed';
  }

  @override
  String jobsCompletedPlural(Object count) {
    return '$count jobs completed';
  }

  @override
  String get counterOffer => 'Counter-Offer';

  @override
  String get price => 'Price';

  @override
  String get note => 'Note';

  @override
  String get sendOffer => 'Send Offer';

  @override
  String get offerSent => 'Offer sent';

  @override
  String failedToSendOffer(Object error) {
    return 'Failed to send offer: $error';
  }

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get editName => 'Edit Name';

  @override
  String get editPhone => 'Edit Phone';

  @override
  String get editTrade => 'Edit Trade';

  @override
  String get editPriceRange => 'Edit Price Range';

  @override
  String get priceRange => 'Price Range';
}
