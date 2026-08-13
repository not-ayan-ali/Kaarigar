import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kaarigar'**
  String get appTitle;

  /// No description provided for @locationRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Location is required. Please enable GPS.'**
  String get locationRequiredError;

  /// No description provided for @invalidPriceError.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid numbers for price.'**
  String get invalidPriceError;

  /// No description provided for @profileCreated.
  ///
  /// In en, this message translates to:
  /// **'Profile Created'**
  String get profileCreated;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goToHome;

  /// No description provided for @failedToSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to save profile: {error}'**
  String failedToSaveProfile(Object error);

  /// No description provided for @createWorkerProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Worker Profile'**
  String get createWorkerProfile;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @failedToLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile: {error}'**
  String failedToLoadProfile(Object error);

  /// No description provided for @jobAccepted.
  ///
  /// In en, this message translates to:
  /// **'Job accepted!'**
  String get jobAccepted;

  /// No description provided for @failedToAcceptJob.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept job: {error}'**
  String failedToAcceptJob(Object error);

  /// No description provided for @findingWorkersNearYou.
  ///
  /// In en, this message translates to:
  /// **'Finding workers near you...'**
  String get findingWorkersNearYou;

  /// No description provided for @workerProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Worker profile not found'**
  String get workerProfileNotFound;

  /// No description provided for @errorText.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorText(Object error);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @noOpenJobsRightNow.
  ///
  /// In en, this message translates to:
  /// **'No open jobs right now'**
  String get noOpenJobsRightNow;

  /// No description provided for @couldNotLoadRatings.
  ///
  /// In en, this message translates to:
  /// **'Could not load ratings'**
  String get couldNotLoadRatings;

  /// No description provided for @noJobsAcceptedYet.
  ///
  /// In en, this message translates to:
  /// **'No jobs accepted yet'**
  String get noJobsAcceptedYet;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @rated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get rated;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @ratingSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Rating submitted!'**
  String get ratingSubmitted;

  /// No description provided for @failedToSubmitRating.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit rating: {error}'**
  String failedToSubmitRating(Object error);

  /// No description provided for @submitRating.
  ///
  /// In en, this message translates to:
  /// **'Submit Rating'**
  String get submitRating;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @followDeviceTheme.
  ///
  /// In en, this message translates to:
  /// **'Follow your device theme'**
  String get followDeviceTheme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @alwaysUseLightMode.
  ///
  /// In en, this message translates to:
  /// **'Always use light mode'**
  String get alwaysUseLightMode;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @alwaysUseDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Always use dark mode'**
  String get alwaysUseDarkMode;

  /// No description provided for @failedToCompleteJob.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete job. Please try again.'**
  String get failedToCompleteJob;

  /// No description provided for @jobPosted.
  ///
  /// In en, this message translates to:
  /// **'Job Posted'**
  String get jobPosted;

  /// No description provided for @loadingJobDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading job details...'**
  String get loadingJobDetails;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong:\n{error}'**
  String somethingWentWrong(Object error);

  /// No description provided for @jobInProgress.
  ///
  /// In en, this message translates to:
  /// **'Job In Progress'**
  String get jobInProgress;

  /// No description provided for @chatWithWorker.
  ///
  /// In en, this message translates to:
  /// **'Chat with Worker'**
  String get chatWithWorker;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Complete'**
  String get markComplete;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @jobCompleted.
  ///
  /// In en, this message translates to:
  /// **'Job Completed'**
  String get jobCompleted;

  /// No description provided for @notifyingNearbyWorkers.
  ///
  /// In en, this message translates to:
  /// **'Notifying Nearby Workers'**
  String get notifyingNearbyWorkers;

  /// No description provided for @loadingWorkerDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading worker details...'**
  String get loadingWorkerDetails;

  /// No description provided for @couldNotLoadWorkerDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not load worker details.'**
  String get couldNotLoadWorkerDetails;

  /// No description provided for @noWorkerDetailsFound.
  ///
  /// In en, this message translates to:
  /// **'No worker details found.'**
  String get noWorkerDetailsFound;

  /// No description provided for @findingNearbyWorkers.
  ///
  /// In en, this message translates to:
  /// **'Finding nearby workers...'**
  String get findingNearbyWorkers;

  /// No description provided for @seedDemoData.
  ///
  /// In en, this message translates to:
  /// **'Seed Demo Data'**
  String get seedDemoData;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @postAJob.
  ///
  /// In en, this message translates to:
  /// **'Post a Job'**
  String get postAJob;

  /// No description provided for @urgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get urgency;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @postJob.
  ///
  /// In en, this message translates to:
  /// **'Post Job'**
  String get postJob;

  /// No description provided for @errorLoadingJobs.
  ///
  /// In en, this message translates to:
  /// **'Error loading jobs:\n{error}'**
  String errorLoadingJobs(Object error);

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @postANewJob.
  ///
  /// In en, this message translates to:
  /// **'Post a New Job'**
  String get postANewJob;

  /// No description provided for @noActiveJobs.
  ///
  /// In en, this message translates to:
  /// **'No active jobs'**
  String get noActiveJobs;

  /// No description provided for @failedToSendMessages.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message. Check your connection.'**
  String get failedToSendMessages;

  /// No description provided for @loadingMessages.
  ///
  /// In en, this message translates to:
  /// **'Loading messages...'**
  String get loadingMessages;

  /// No description provided for @errorLoadingMessages.
  ///
  /// In en, this message translates to:
  /// **'Error loading messages:\n{error}'**
  String errorLoadingMessages(Object error);

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @iNeedAWorker.
  ///
  /// In en, this message translates to:
  /// **'I need a worker'**
  String get iNeedAWorker;

  /// No description provided for @iAmAWorker.
  ///
  /// In en, this message translates to:
  /// **'I am a worker'**
  String get iAmAWorker;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Please try again.'**
  String get signInFailed;

  /// No description provided for @noRoleFound.
  ///
  /// In en, this message translates to:
  /// **'No role found. Please sign up.'**
  String get noRoleFound;

  /// No description provided for @signUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign up failed. Please try again.'**
  String get signUpFailed;

  /// No description provided for @somethingWentWrongGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String somethingWentWrongGeneric(Object error);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loadingYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile...'**
  String get loadingYourProfile;

  /// No description provided for @couldNotLoadYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Check your connection.'**
  String get couldNotLoadYourProfile;

  /// No description provided for @checkingProfile.
  ///
  /// In en, this message translates to:
  /// **'Checking profile...'**
  String get checkingProfile;

  /// No description provided for @noRoleAssigned.
  ///
  /// In en, this message translates to:
  /// **'Your account has no role assigned. Please sign up again.'**
  String get noRoleAssigned;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get urdu;

  /// No description provided for @findTrustedWorkersNearYou.
  ///
  /// In en, this message translates to:
  /// **'Find trusted workers near you'**
  String get findTrustedWorkersNearYou;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Kaarigar'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Kaarigar connects you with nearby verified workers — electricians, plumbers, tailors, AC technicians, and carpenters.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Post a Job'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Describe your task, pick your budget and urgency, and we\'ll match you with the best workers in your area.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Get Matched to Jobs'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Workers receive job alerts that match their trade and location. Browse, pick, and accept jobs that fit your schedule.'**
  String get onboardingDesc3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In en, this message translates to:
  /// **'Ratings & Trust'**
  String get onboardingTitle4;

  /// No description provided for @onboardingDesc4.
  ///
  /// In en, this message translates to:
  /// **'After every job, both sides rate each other. High ratings build trust and lead to better matches for everyone.'**
  String get onboardingDesc4;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAccount;

  /// No description provided for @joiningAs.
  ///
  /// In en, this message translates to:
  /// **'Joining as {role}'**
  String joiningAs(Object role);

  /// No description provided for @customerRole.
  ///
  /// In en, this message translates to:
  /// **'a Customer'**
  String get customerRole;

  /// No description provided for @workerRole.
  ///
  /// In en, this message translates to:
  /// **'a Worker'**
  String get workerRole;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @tapToPostJob.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to post a new job.'**
  String get tapToPostJob;

  /// No description provided for @selectTrade.
  ///
  /// In en, this message translates to:
  /// **'Select Trade'**
  String get selectTrade;

  /// No description provided for @whatWorkerNeeded.
  ///
  /// In en, this message translates to:
  /// **'What kind of worker do you need?'**
  String get whatWorkerNeeded;

  /// No description provided for @shortDescription.
  ///
  /// In en, this message translates to:
  /// **'Short Description'**
  String get shortDescription;

  /// No description provided for @describeWorkNeeded.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe the work needed'**
  String get describeWorkNeeded;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a description'**
  String get enterDescription;

  /// No description provided for @fetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching location...'**
  String get fetchingLocation;

  /// No description provided for @locationAcquired.
  ///
  /// In en, this message translates to:
  /// **'Location acquired'**
  String get locationAcquired;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable - enable GPS'**
  String get locationUnavailable;

  /// No description provided for @workerAcceptedJob.
  ///
  /// In en, this message translates to:
  /// **'A worker has accepted your job and is on the way!'**
  String get workerAcceptedJob;

  /// No description provided for @jobMarkedComplete.
  ///
  /// In en, this message translates to:
  /// **'This job has been marked as complete.'**
  String get jobMarkedComplete;

  /// No description provided for @searchingWorkers.
  ///
  /// In en, this message translates to:
  /// **'Searching for available workers nearby...'**
  String get searchingWorkers;

  /// No description provided for @noWorkersForTrade.
  ///
  /// In en, this message translates to:
  /// **'No workers available for this trade right now.'**
  String get noWorkersForTrade;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name as it appears on ID'**
  String get fullNameHint;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @trade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get trade;

  /// No description provided for @serviceArea.
  ///
  /// In en, this message translates to:
  /// **'Service Area'**
  String get serviceArea;

  /// No description provided for @serviceAreaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Downtown, Westside, Citywide'**
  String get serviceAreaHint;

  /// No description provided for @enterServiceArea.
  ///
  /// In en, this message translates to:
  /// **'Enter service area'**
  String get enterServiceArea;

  /// No description provided for @priceMin.
  ///
  /// In en, this message translates to:
  /// **'Price Min'**
  String get priceMin;

  /// No description provided for @minCharge.
  ///
  /// In en, this message translates to:
  /// **'Minimum charge'**
  String get minCharge;

  /// No description provided for @priceMax.
  ///
  /// In en, this message translates to:
  /// **'Price Max'**
  String get priceMax;

  /// No description provided for @maxCharge.
  ///
  /// In en, this message translates to:
  /// **'Maximum charge'**
  String get maxCharge;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Clients will use this to contact you'**
  String get phoneHint;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhone;

  /// No description provided for @profileCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your worker profile has been saved successfully.'**
  String get profileCreatedMessage;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @sendMessageToStart.
  ///
  /// In en, this message translates to:
  /// **'Send a message to start the conversation.'**
  String get sendMessageToStart;

  /// No description provided for @howWasExperience.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get howWasExperience;

  /// No description provided for @tapStarToRate.
  ///
  /// In en, this message translates to:
  /// **'Tap a star to rate'**
  String get tapStarToRate;

  /// No description provided for @shareExperience.
  ///
  /// In en, this message translates to:
  /// **'Share your experience (optional)...'**
  String get shareExperience;

  /// No description provided for @poor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get poor;

  /// No description provided for @fair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get fair;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @veryGood.
  ///
  /// In en, this message translates to:
  /// **'Very Good'**
  String get veryGood;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @seedDatabase.
  ///
  /// In en, this message translates to:
  /// **'Seed Database'**
  String get seedDatabase;

  /// No description provided for @seedDescription.
  ///
  /// In en, this message translates to:
  /// **'This will create demo worker profiles, sample customers,\nand completed jobs with ratings in Firestore.\n\nRun this once before your live demo.'**
  String get seedDescription;

  /// No description provided for @seedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Database seeded successfully!\n10 workers, 2 customers, 3 completed jobs with ratings.'**
  String get seedSuccess;

  /// No description provided for @seedPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied — seed only works via Firebase Console or CLI script (scripts/seed.dart).'**
  String get seedPermissionDenied;

  /// No description provided for @seeding.
  ///
  /// In en, this message translates to:
  /// **'Seeding...'**
  String get seeding;

  /// No description provided for @seedingDatabase.
  ///
  /// In en, this message translates to:
  /// **'Seeding database...'**
  String get seedingDatabase;

  /// No description provided for @seedDatabaseBtn.
  ///
  /// In en, this message translates to:
  /// **'Seed Database'**
  String get seedDatabaseBtn;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @idProofHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name as it appears on ID'**
  String get idProofHint;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get googleSignInFailed;

  /// No description provided for @accountExistsWithDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered with a password. Please sign in using your email and password instead.'**
  String get accountExistsWithDifferentCredential;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get googleSignInCancelled;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} review'**
  String reviewCount(Object count);

  /// No description provided for @reviewCountPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewCountPlural(Object count);

  /// No description provided for @jobsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} job completed'**
  String jobsCompleted(Object count);

  /// No description provided for @jobsCompletedPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} jobs completed'**
  String jobsCompletedPlural(Object count);

  /// No description provided for @counterOffer.
  ///
  /// In en, this message translates to:
  /// **'Counter-Offer'**
  String get counterOffer;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @sendOffer.
  ///
  /// In en, this message translates to:
  /// **'Send Offer'**
  String get sendOffer;

  /// No description provided for @offerSent.
  ///
  /// In en, this message translates to:
  /// **'Offer sent'**
  String get offerSent;

  /// No description provided for @failedToSendOffer.
  ///
  /// In en, this message translates to:
  /// **'Failed to send offer: {error}'**
  String failedToSendOffer(Object error);

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit Name'**
  String get editName;

  /// No description provided for @editPhone.
  ///
  /// In en, this message translates to:
  /// **'Edit Phone'**
  String get editPhone;

  /// No description provided for @editTrade.
  ///
  /// In en, this message translates to:
  /// **'Edit Trade'**
  String get editTrade;

  /// No description provided for @editPriceRange.
  ///
  /// In en, this message translates to:
  /// **'Edit Price Range'**
  String get editPriceRange;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price Range'**
  String get priceRange;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
