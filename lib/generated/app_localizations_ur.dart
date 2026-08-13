// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get home => 'گھر';

  @override
  String get appTitle => 'کاریگر';

  @override
  String get locationRequiredError =>
      'لوکیشن درکار ہے۔ براہ کرم GPS فعال کریں۔';

  @override
  String get invalidPriceError => 'براہ کرم قیمت کے لیے درست نمبر درج کریں۔';

  @override
  String get profileCreated => 'پروفائل بن گیا';

  @override
  String get goToHome => 'ہوم پر جائیں';

  @override
  String failedToSaveProfile(Object error) {
    return 'پروفائل محفوظ کرنے میں ناکامی: $error';
  }

  @override
  String get createWorkerProfile => 'ورکر پروفائل بنائیں';

  @override
  String get saveProfile => 'پروفائل محفوظ کریں';

  @override
  String failedToLoadProfile(Object error) {
    return 'پروفائل لوڈ کرنے میں ناکامی: $error';
  }

  @override
  String get jobAccepted => 'نوکری قبول کر لی گئی!';

  @override
  String failedToAcceptJob(Object error) {
    return 'نوکری قبول کرنے میں ناکامی: $error';
  }

  @override
  String get findingWorkersNearYou => 'آپ کے قریب ورکرز تلاش کیے جا رہے ہیں...';

  @override
  String get workerProfileNotFound => 'ورکر پروفائل نہیں ملا';

  @override
  String errorText(Object error) {
    return 'خرابی: $error';
  }

  @override
  String get accept => 'قبول کریں';

  @override
  String get noOpenJobsRightNow => 'فی الحال کوئی کھلی نوکری نہیں';

  @override
  String get couldNotLoadRatings => 'ریٹنگز لوڈ نہیں ہو سکیں';

  @override
  String get noJobsAcceptedYet => 'ابھی تک کوئی نوکری قبول نہیں کی گئی';

  @override
  String get inProgress => 'جاری ہے';

  @override
  String get completed => 'مکمل';

  @override
  String get rated => 'ریٹ کیا گیا';

  @override
  String get rate => 'ریٹ کریں';

  @override
  String get chat => 'چیٹ';

  @override
  String get ratingSubmitted => 'ریٹنگ جمع کر دی گئی!';

  @override
  String failedToSubmitRating(Object error) {
    return 'ریٹنگ جمع کرنے میں ناکامی: $error';
  }

  @override
  String get submitRating => 'ریٹنگ جمع کریں';

  @override
  String get settings => 'ترتیبات';

  @override
  String get appTheme => 'ایپ تھیم';

  @override
  String get systemDefault => 'سسٹم ڈیفالٹ';

  @override
  String get followDeviceTheme => 'اپنے ڈیوائس کے تھیم کی پیروی کریں';

  @override
  String get light => 'لائٹ';

  @override
  String get alwaysUseLightMode => 'ہمیشہ لائٹ موڈ استعمال کریں';

  @override
  String get dark => 'ڈارک';

  @override
  String get alwaysUseDarkMode => 'ہمیشہ ڈارک موڈ استعمال کریں';

  @override
  String get failedToCompleteJob =>
      'نوکری مکمل کرنے میں ناکامی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get jobPosted => 'نوکری پوسٹ ہو گئی';

  @override
  String get loadingJobDetails => 'نوکری کی تفصیلات لوڈ ہو رہی ہیں...';

  @override
  String somethingWentWrong(Object error) {
    return 'کچھ غلط ہو گیا:\n$error';
  }

  @override
  String get jobInProgress => 'نوکری جاری ہے';

  @override
  String get chatWithWorker => 'ورکر کے ساتھ چیٹ کریں';

  @override
  String get markComplete => 'مکمل نشان زد کریں';

  @override
  String get backToHome => 'ہوم پر واپس جائیں';

  @override
  String get jobCompleted => 'نوکری مکمل ہو گئی';

  @override
  String get notifyingNearbyWorkers => 'قریبی ورکرز کو مطلع کیا جا رہا ہے';

  @override
  String get loadingWorkerDetails => 'ورکر کی تفصیلات لوڈ ہو رہی ہیں...';

  @override
  String get couldNotLoadWorkerDetails => 'ورکر کی تفصیلات لوڈ نہیں ہو سکیں.';

  @override
  String get noWorkerDetailsFound => 'کوئی ورکر کی تفصیلات نہیں ملیں.';

  @override
  String get findingNearbyWorkers => 'قریبی ورکرز تلاش کیے جا رہے ہیں...';

  @override
  String get seedDemoData => 'ڈیمو ڈیٹا سیڈ کریں';

  @override
  String get back => 'واپس';

  @override
  String get postAJob => 'نوکری پوسٹ کریں';

  @override
  String get urgency => 'عجلت';

  @override
  String get now => 'اب';

  @override
  String get scheduled => 'شیڈول شدہ';

  @override
  String get postJob => 'نوکری پوسٹ کریں';

  @override
  String errorLoadingJobs(Object error) {
    return 'نوکریاں لوڈ کرنے میں خرابی:\n$error';
  }

  @override
  String get viewDetails => 'تفصیلات دیکھیں';

  @override
  String get postANewJob => 'ایک نئی نوکری پوسٹ کریں';

  @override
  String get noActiveJobs => 'کوئی فعال نوکریاں نہیں';

  @override
  String get failedToSendMessages =>
      'پیغام بھیجنے میں ناکامی۔ اپنا کنکشن چیک کریں۔';

  @override
  String get loadingMessages => 'پیغامات لوڈ ہو رہے ہیں...';

  @override
  String errorLoadingMessages(Object error) {
    return 'پیغامات لوڈ کرنے میں خرابی:\n$error';
  }

  @override
  String get noMessagesYet => 'ابھی تک کوئی پیغام نہیں';

  @override
  String get iNeedAWorker => 'مجھے ایک ورکر کی ضرورت ہے';

  @override
  String get iAmAWorker => 'میں ایک ورکر ہوں';

  @override
  String get signInFailed => 'سائن ان ناکام ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get noRoleFound => 'کوئی کردار نہیں ملا۔ براہ کرم سائن اپ کریں۔';

  @override
  String get signUpFailed => 'سائن اپ ناکام ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String somethingWentWrongGeneric(Object error) {
    return 'کچھ غلط ہو گیا: $error';
  }

  @override
  String get loading => 'لوڈ ہو رہا ہے...';

  @override
  String get loadingYourProfile => 'آپ کا پروفائل لوڈ ہو رہا ہے...';

  @override
  String get couldNotLoadYourProfile =>
      'آپ کا پروفائل لوڈ نہیں ہو سکا۔ اپنا کنکشن چیک کریں۔';

  @override
  String get checkingProfile => 'پروفائل چیک ہو رہا ہے...';

  @override
  String get noRoleAssigned =>
      'آپ کے اکاؤنٹ کو کوئی کردار تفویض نہیں کیا گیا ہے۔ براہ کرم دوبارہ سائن اپ کریں۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get language => 'زبان';

  @override
  String get english => 'انگریزی';

  @override
  String get urdu => 'اردو';

  @override
  String get findTrustedWorkersNearYou => 'قریبی قابل اعتماد ورکرز تلاش کریں';

  @override
  String get onboardingSkip => 'چھوڑیں';

  @override
  String get onboardingNext => 'اگلا';

  @override
  String get onboardingGetStarted => 'شروع کریں';

  @override
  String get onboardingTitle1 => 'کاریگر میں خوش آمدید';

  @override
  String get onboardingDesc1 =>
      'کاریگر آپ کو قریبی تصدیق شدہ ورکرز — الیکٹریشن، پلمبر، درزی، AC ٹیکنیشن، اور بڑھئی — سے جوڑتا ہے۔';

  @override
  String get onboardingTitle2 => 'نوکری پوسٹ کریں';

  @override
  String get onboardingDesc2 =>
      'اپنا کام بیان کریں، اپنا بجٹ اور عجلت منتخب کریں، اور ہم آپ کو آپ کے علاقے کے بہترین ورکرز سے ملا دیں گے۔';

  @override
  String get onboardingTitle3 => 'نوکریوں سے ملاپ حاصل کریں';

  @override
  String get onboardingDesc3 =>
      'ورکرز کو ان کی مہارت اور مقام کے مطابق نوکریوں کے اطلاع ملتے ہیں۔ اپنے شیڈول کے مطابق نوکریاں براؤز، منتخب اور قبول کریں۔';

  @override
  String get onboardingTitle4 => 'ریٹنگز اور اعتماد';

  @override
  String get onboardingDesc4 =>
      'ہر نوکری کے بعد، دونوں فریق ایک دوسرے کو ریٹ کرتے ہیں۔ اعلیٰ ریٹنگز اعتماد بڑھاتی ہیں اور سب کے لیے بہتر ملاپ کا باعث بنتی ہیں۔';

  @override
  String get howItWorks => 'یہ کیسے کام کرتا ہے';

  @override
  String get email => 'ای میل';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get passwordMinLength => 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے';

  @override
  String get enterEmail => 'اپنا ای میل درج کریں';

  @override
  String get login => 'لاگ ان';

  @override
  String get signUp => 'سائن اپ';

  @override
  String get dontHaveAccount => 'اکاؤنٹ نہیں ہے؟ سائن اپ کریں';

  @override
  String get alreadyHaveAccount => 'پہلے سے اکاؤنٹ ہے؟ لاگ ان کریں';

  @override
  String joiningAs(Object role) {
    return '$role کے طور پر شامل ہو رہے ہیں';
  }

  @override
  String get customerRole => 'ایک کسٹمر';

  @override
  String get workerRole => 'ایک ورکر';

  @override
  String get open => 'کھلا';

  @override
  String get tapToPostJob =>
      'نئی نوکری پوسٹ کرنے کے لیے نیچے دیئے گئے بٹن کو تھپتھپائیں۔';

  @override
  String get selectTrade => 'ٹریڈ منتخب کریں';

  @override
  String get whatWorkerNeeded => 'آپ کو کس قسم کے ورکر کی ضرورت ہے؟';

  @override
  String get shortDescription => 'مختصر تفصیل';

  @override
  String get describeWorkNeeded => 'مطلوبہ کام کی مختصر وضاحت کریں';

  @override
  String get enterDescription => 'تفصیل درج کریں';

  @override
  String get fetchingLocation => 'لوکیشن حاصل کی جا رہی ہے...';

  @override
  String get locationAcquired => 'لوکیشن حاصل ہو گئی';

  @override
  String get locationUnavailable => 'لوکیشن دستیاب نہیں - GPS فعال کریں';

  @override
  String get workerAcceptedJob =>
      'ایک ورکر نے آپ کی نوکری قبول کر لی ہے اور راستے میں ہے!';

  @override
  String get jobMarkedComplete => 'اس نوکری کو مکمل نشان زد کر دیا گیا ہے۔';

  @override
  String get searchingWorkers => 'قریبی دستیاب ورکرز تلاش کیے جا رہے ہیں...';

  @override
  String get noWorkersForTrade =>
      'اس وقت اس ٹریڈ کے لیے کوئی ورکر دستیاب نہیں۔';

  @override
  String get fullName => 'مکمل نام';

  @override
  String get fullNameHint => 'اپنا مکمل نام درج کریں جیسا کہ شناختی کارڈ پر ہے';

  @override
  String get enterName => 'اپنا نام درج کریں';

  @override
  String get trade => 'ٹریڈ';

  @override
  String get serviceArea => 'سروس ایریا';

  @override
  String get serviceAreaHint => 'مثلاً ڈاؤن ٹاؤن، ویسٹ سائیڈ، شہر بھر';

  @override
  String get enterServiceArea => 'سروس ایریا درج کریں';

  @override
  String get priceMin => 'کم از کم قیمت';

  @override
  String get minCharge => 'کم سے کم چارج';

  @override
  String get priceMax => 'زیادہ سے زیادہ قیمت';

  @override
  String get maxCharge => 'زیادہ سے زیادہ چارج';

  @override
  String get phoneNumber => 'فون نمبر';

  @override
  String get phoneHint => 'گاہک آپ سے رابطہ کرنے کے لیے یہ استعمال کریں گے';

  @override
  String get enterPhone => 'فون نمبر درج کریں';

  @override
  String get profileCreatedMessage =>
      'آپ کا ورکر پروفائل کامیابی سے محفوظ ہو گیا ہے۔';

  @override
  String get typeMessage => 'پیغام ٹائپ کریں...';

  @override
  String get sendMessageToStart => 'گفتگو شروع کرنے کے لیے پیغام بھیجیں۔';

  @override
  String get howWasExperience => 'آپ کا تجربہ کیسا تھا؟';

  @override
  String get tapStarToRate => 'ریٹ دینے کے لیے ستارے پر تھپتھپائیں';

  @override
  String get shareExperience => 'اپنا تجربہ شیئر کریں (اختیاری)...';

  @override
  String get poor => 'ناقص';

  @override
  String get fair => 'تھوک';

  @override
  String get good => 'اچھا';

  @override
  String get veryGood => 'بہت اچھا';

  @override
  String get excellent => 'شاندار';

  @override
  String get seedDatabase => 'ڈیٹا بیس سیڈ کریں';

  @override
  String get seedDescription =>
      'یہ ڈیمو ورکر پروفائلز، نمونہ کسٹمرز، اور Firestore میں ریٹنگز کے ساتھ مکمل نوکریاں بنائے گا۔\n\nلائیو ڈیمو سے پہلے ایک بار چلائیں۔';

  @override
  String get seedSuccess =>
      'ڈیٹا بیس کامیابی سے سیڈ ہو گیا!\n10 ورکرز، 2 کسٹمرز، 3 ریٹنگز کے ساتھ مکمل نوکریاں۔';

  @override
  String get seedPermissionDenied =>
      'اجازت سے انکار — سیڈ صرف Firebase Console یا CLI اسکرپٹ (scripts/seed.dart) کے ذریعے کام کرتا ہے۔';

  @override
  String get seeding => 'سیڈ ہو رہا ہے...';

  @override
  String get seedingDatabase => 'ڈیٹا بیس سیڈ ہو رہا ہے...';

  @override
  String get seedDatabaseBtn => 'ڈیٹا بیس سیڈ کریں';

  @override
  String get requiredField => 'ضروری';

  @override
  String get idProofHint => 'اپنا مکمل نام درج کریں جیسا کہ شناختی کارڈ پر ہے';

  @override
  String get signInWithGoogle => 'Google سے سائن ان کریں';

  @override
  String get googleSignInFailed =>
      'Google سائن ان ناکام ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get accountExistsWithDifferentCredential =>
      'یہ ای میل پہلے سے پاس ورڈ کے ساتھ رجسٹرڈ ہے۔ براہ کرم اپنے ای میل اور پاس ورڈ سے سائن ان کریں۔';

  @override
  String get googleSignInCancelled => 'Google سائن ان منسوخ کر دیا گیا۔';

  @override
  String reviewCount(Object count) {
    return '$count جائزہ';
  }

  @override
  String reviewCountPlural(Object count) {
    return '$count جائزے';
  }

  @override
  String jobsCompleted(Object count) {
    return '$count نوکری مکمل';
  }

  @override
  String jobsCompletedPlural(Object count) {
    return '$count نوکریاں مکمل';
  }

  @override
  String get counterOffer => 'کاؤنٹر آفر';

  @override
  String get price => 'قیمت';

  @override
  String get note => 'نوٹ';

  @override
  String get sendOffer => 'آفر بھیجیں';

  @override
  String get offerSent => 'آفر بھیج دی گئی';

  @override
  String failedToSendOffer(Object error) {
    return 'آفر بھیجنے میں ناکامی: $error';
  }

  @override
  String get profile => 'پروفائل';

  @override
  String get editProfile => 'پروفائل میں ترمیم کریں';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get signOutConfirm => 'کیا آپ واقعی سائن آؤٹ کرنا چاہتے ہیں؟';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get profileUpdated => 'پروفائل کامیابی سے اپ ڈیٹ ہو گیا';

  @override
  String get noRatingsYet => 'ابھی تک کوئی ریٹنگ نہیں';

  @override
  String get editName => 'نام میں ترمیم کریں';

  @override
  String get editPhone => 'فون نمبر میں ترمیم کریں';

  @override
  String get editTrade => 'ٹریڈ میں ترمیم کریں';

  @override
  String get editPriceRange => 'قیمت کی حدود میں ترمیم کریں';

  @override
  String get priceRange => 'قیمت کی حد';
}
