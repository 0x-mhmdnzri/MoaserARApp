// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'تور مجازی\nموزه هنرهای معاصر تهران';

  @override
  String get appTitleShort => 'TMOCA VIRTUAL TOUR';

  @override
  String get splashTagline =>
      'از هر جا در موزه قدم بزنید، به اطراف نگاه کنید و درباره‌ی آثار بخوانید.';

  @override
  String get splashLoading => 'در حال آماده‌سازی تور و نقشه…';

  @override
  String get splashStart => 'شروع تور';

  @override
  String get splashDemoNote => 'نسخه‌ی نمایشی · تصاویر ۳۶۰° طبقه‌ی ۱';

  @override
  String get logoLabel => 'نشان تور مجازی';

  @override
  String get skip => 'رد کردن';

  @override
  String get next => 'بعدی';

  @override
  String onboardingStep(String step, String total) {
    return 'راهنما · $step از $total';
  }

  @override
  String get ob1Title => 'به اطراف نگاه کنید';

  @override
  String get ob1Body =>
      'تصویر بالا را با انگشت بکشید. در تور می‌توانید با دو انگشت بزرگ‌نمایی کنید یا با روشن کردن حسگر حرکتی، گوشی را بچرخانید.';

  @override
  String get ob2Title => 'قدم بزنید و کشف کنید';

  @override
  String get ob2Body =>
      'روی پیکان سفید روی زمین بزنید تا جلو بروید. روی نقطه‌های سفید کنار آثار بزنید تا مشخصاتشان را ببینید.';

  @override
  String get ob2Enter => 'ورود به موزه';

  @override
  String get loginTitle => 'ورود یا ثبت‌نام';

  @override
  String get loginBody =>
      'شماره‌ی موبایل خود را وارد کنید. یک کد ۶ رقمی برایتان پیامک می‌شود. رمز عبور لازم نیست.';

  @override
  String get loginPhone => 'شماره‌ی موبایل';

  @override
  String get loginPhoneHint => '912 345 6789';

  @override
  String get loginPhoneExample =>
      'مثال: ۰۹۱۲۳۴۵۶۷۸۹ — صفر اول را لازم نیست بزنید';

  @override
  String get loginSend => 'دریافت کد تأیید';

  @override
  String get loginTerms => 'با ورود، شرایط استفاده و حریم خصوصی را می‌پذیرید.';

  @override
  String get otpBack => 'بازگشت و ویرایش شماره';

  @override
  String get otpTitle => 'کد تأیید را وارد کنید';

  @override
  String otpBody(String phone) {
    return 'کد ۶ رقمی به شماره‌ی $phone پیامک شد.';
  }

  @override
  String get otpEdit => 'ویرایش شماره';

  @override
  String get otpLabel => 'کد تأیید ۶ رقمی';

  @override
  String get otpResendIn => 'ارسال دوباره تا';

  @override
  String get otpResend => 'ارسال دوباره‌ی کد';

  @override
  String get otpDemoHint => 'نسخه‌ی نمایشی: کد ۱۲۳۴۵۶ است.';

  @override
  String get backToMap => 'بازگشت به نقشه';

  @override
  String get compass => 'قطب‌نما؛ برای رو به شمال بزنید';

  @override
  String nodeSubtitle(String floor, String index, String total, String date) {
    return '$floor · مکان $index از $total · عکس‌برداری: $date';
  }

  @override
  String get dateTodo => '[تاریخ — TODO]';

  @override
  String get settings => 'تنظیمات و حساب کاربری';

  @override
  String floorN(String n) {
    return 'طبقه $n';
  }

  @override
  String get floor => 'طبقه';

  @override
  String get badge360 => '۳۶۰°';

  @override
  String get photo360 => 'عکس ۳۶۰°';

  @override
  String get badgeFlat => 'عکس تخت';

  @override
  String get gyro => 'حسگر حرکتی';

  @override
  String get zoomIn => 'بزرگ‌نمایی';

  @override
  String get zoomOut => 'کوچک‌نمایی';

  @override
  String goTo(String label) {
    return 'رفتن به $label';
  }

  @override
  String artworkInfo(String title) {
    return 'اطلاعات اثر: $title';
  }

  @override
  String get map => 'نقشه';

  @override
  String get mapLabel => 'نقشه؛ برای دیدن همه‌ی نقاط عکس بزنید';

  @override
  String mapA11y(String floor, String count) {
    return 'نقشه‌ی $floor، $count نقطه‌ی عکس';
  }

  @override
  String get mapSearch => 'جستجوی مکان یا اثر';

  @override
  String get routeLegend => 'مسیر عکس‌برداری‌شده';

  @override
  String get preview => 'پیش‌نمایش';

  @override
  String artCount(String n) {
    return '$n اثر';
  }

  @override
  String get noArt => 'بدون اثر';

  @override
  String get enterTour => 'ورود به تور ۳۶۰°';

  @override
  String get enterFlat => 'مشاهده‌ی عکس';

  @override
  String attribution(String author, String license) {
    return 'تصویر: $author · $license';
  }

  @override
  String get close => 'بستن';

  @override
  String get artworkDetails => 'مشخصات اثر';

  @override
  String get descLang => 'زبان توضیحات';

  @override
  String yearLabel(String year) {
    return 'سال: $year';
  }

  @override
  String get imagePending => 'تصویر این اثر تا تأیید مجوز نمایش داده نمی‌شود';

  @override
  String get licensePending =>
      'مجوز: در انتظار بررسی (LICENSE_TODO) · منبع و انتساب پس از تأیید نمایش داده می‌شود.';

  @override
  String licenseLine(String license, String attribution) {
    return 'مجوز: $license · $attribution';
  }

  @override
  String get back => 'بازگشت به تور';

  @override
  String get exploreTitle => 'مکان‌ها و آثار';

  @override
  String get search => 'جستجو';

  @override
  String get searchHint => 'جستجوی مکان، اثر یا هنرمند';

  @override
  String get floorSelect => 'انتخاب طبقه';

  @override
  String get offline => 'آفلاین هستید؛ مکان‌های ذخیره‌شده باز می‌شوند.';

  @override
  String placesOf(String floor) {
    return 'مکان‌های $floor';
  }

  @override
  String get artworks => 'آثار';

  @override
  String get statusSaved => 'ذخیره‌شده برای آفلاین';

  @override
  String get statusNeedsNet => 'نیاز به اینترنت';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get language => 'زبان';

  @override
  String get appLanguage => 'زبان برنامه';

  @override
  String get gyroSettingSub => 'نگاه به اطراف با چرخاندن گوشی';

  @override
  String get wifiOnly => 'دانلود فقط با Wi-Fi';

  @override
  String get wifiOnlySub => 'صرفه‌جویی در اینترنت همراه';

  @override
  String get offlineCache => 'حافظه‌ی آفلاین';

  @override
  String get clear => 'پاک کردن';

  @override
  String get cacheCleared => 'حافظه‌ی آفلاین پاک شد';

  @override
  String get licenses => 'منابع، انتساب و مجوزها';

  @override
  String get showGuide => 'نمایش دوباره‌ی راهنما';

  @override
  String get logout => 'خروج از حساب';

  @override
  String get contentLicenses => 'محتوای تور';

  @override
  String get softwareLicenses => 'مجوز کتابخانه‌های نرم‌افزاری';

  @override
  String get licenseTodoTitle => 'در انتظار بررسی مجوز';

  @override
  String get errorTitle => 'مشکلی پیش آمد';

  @override
  String get errorTour => 'فایل تور خوانده نشد یا خراب است.';

  @override
  String get errorImage => 'تصویر این مکان در دسترس نیست.';

  @override
  String get errorNeedsWifi =>
      'این مکان هنوز ذخیره نشده و دانلود فقط با Wi-Fi مجاز است.';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get loginValid => 'شماره درست است.';

  @override
  String get loginErrEmpty => 'شماره‌ی موبایل را وارد کنید.';

  @override
  String get loginErrStart => 'شماره‌ی موبایل باید با ۹ شروع شود.';

  @override
  String loginErrLength(String n) {
    return 'شماره باید ۱۰ رقم باشد؛ $n رقم دیگر.';
  }

  @override
  String get loginClear => 'پاک کردن شماره';

  @override
  String loginCount(String n, String total) {
    return '$n/$total';
  }

  @override
  String get otpSent => 'کد تأیید پیامک شد';

  @override
  String get otpAutofill => 'نمونه: شبیه‌سازی دریافت خودکار پیامک';

  @override
  String get otpChecking => 'در حال بررسی کد…';

  @override
  String otpWrong(String n) {
    return 'کد اشتباه است. $n تلاش دیگر دارید.';
  }

  @override
  String get otpLocked => 'تلاش‌ها تمام شد. یک کد جدید بگیرید.';

  @override
  String get otpAuto => 'کد را وارد کنید؛ پس از رقم ششم خودکار بررسی می‌شود.';

  @override
  String otpTriesLeft(String n) {
    return '$n تلاش باقی';
  }

  @override
  String get otpWelcome => 'خوش آمدید!';

  @override
  String get otpWelcomeBody =>
      'حساب شما تأیید شد. مکان‌های دیده‌شده و آثار ذخیره‌شده‌تان روی همین حساب می‌ماند.';

  @override
  String get previous => 'قبلی';

  @override
  String get nextOrTry => 'بعدی (یا اول امتحان کنید)';

  @override
  String get obPracticeLabel =>
      'پانورامای تمرینی؛ بکشید یا از دکمه‌ها استفاده کنید';

  @override
  String get obLookDone => 'عالی! همین است.';

  @override
  String get lookLeft => 'نگاه به چپ';

  @override
  String get lookRight => 'نگاه به راست';

  @override
  String get walkForward => 'حرکت به جلو';

  @override
  String get obWalkDone => 'رسیدید به مکان بعدی';

  @override
  String get loadingPlace => 'در حال بارگذاری مکان…';

  @override
  String get movingToNext => 'در حال رفتن به مکان بعدی';

  @override
  String get coachArrow => 'برای جلو رفتن روی پیکان بزنید';

  @override
  String get gotIt => 'فهمیدم';

  @override
  String get fullscreen => 'حالت تمام‌صفحه';

  @override
  String get showControls => 'نمایش کنترل‌ها';

  @override
  String get closeArtwork => 'بستن مشخصات اثر';

  @override
  String zoomToast(String z) {
    return 'بزرگ‌نمایی ×$z';
  }

  @override
  String get gyroOnToast => 'حسگر حرکتی روشن شد؛ گوشی را بچرخانید';

  @override
  String get gyroOffToast => 'حسگر حرکتی خاموش شد';

  @override
  String get facingNorth => 'رو به شمال';

  @override
  String get searchPlaces => 'جستجوی مکان‌ها';

  @override
  String get closeToTour => 'بستن و بازگشت به تور';

  @override
  String get textBigger => 'بزرگ کردن متن';

  @override
  String get textSmaller => 'کوچک کردن متن';

  @override
  String get showInTour => 'نمایش در تور';

  @override
  String get readMore => 'بیشتر بخوانید';

  @override
  String get less => 'کمتر';

  @override
  String get fullPage => 'صفحه‌ی کامل';

  @override
  String get collapse => 'کوچک کردن';

  @override
  String get expand => 'بزرگ کردن';

  @override
  String get licensePendingShort => 'مجوز: در انتظار بررسی (LICENSE_TODO)';

  @override
  String get savedAdded => 'به مجموعه‌ی من اضافه شد';

  @override
  String get savedRemoved => 'از مجموعه‌ی من حذف شد';

  @override
  String get saveToCollection => 'ذخیره در مجموعه‌ی من';

  @override
  String get lastPlace => 'آخرین مکان شما';

  @override
  String get resumeHere => 'ادامه از همین‌جا';

  @override
  String get typeArtwork => 'اثر هنری';

  @override
  String get clearSearch => 'پاک کردن جستجو';

  @override
  String get recentSearches => 'جستجوهای اخیر:';

  @override
  String get dismiss => 'بستن پیام';

  @override
  String get searchResults => 'نتیجه‌های جستجو';

  @override
  String itemCount(String n) {
    return '$n مورد';
  }

  @override
  String get statusOnline => 'آنلاین';

  @override
  String get loading => 'در حال بارگذاری';

  @override
  String noResultsFor(String q) {
    return 'نتیجه‌ای برای «$q» پیدا نشد';
  }

  @override
  String get noResultsHint =>
      'املای کلمه را بررسی کنید یا نام گالری را جستجو کنید.';

  @override
  String get backLabel => 'بازگشت';

  @override
  String get tourAndData => 'تجربه‌ی تور و داده';

  @override
  String get gyroOnShort => 'حسگر حرکتی روشن شد';

  @override
  String get wifiOnlyOn => 'فقط با Wi-Fi دانلود می‌شود';

  @override
  String get wifiOnlyOff => 'دانلود با اینترنت همراه هم مجاز شد';

  @override
  String get calmMotion => 'کاهش حرکت';

  @override
  String get calmMotionSub => 'جابه‌جایی نرم و بدون زوم';

  @override
  String get calmOn => 'انیمیشن‌ها ملایم شدند';

  @override
  String get calmOff => 'انیمیشن‌ها عادی شدند';

  @override
  String get haptics => 'لرزش لمسی';

  @override
  String get hapticsSub => 'بازخورد کوتاه هنگام حرکت';

  @override
  String get hapticsOn => 'لرزش لمسی روشن شد';

  @override
  String get hapticsOff => 'لرزش لمسی خاموش شد';

  @override
  String get clearing => 'در حال پاک کردن…';

  @override
  String get cacheEmpty => 'خالی است';

  @override
  String cacheSize(String mb) {
    return '$mb مگابایت';
  }

  @override
  String get clearConfirm => 'پاک شود';

  @override
  String get cancel => 'انصراف';

  @override
  String get accountAbout => 'حساب و درباره';

  @override
  String get appVersion => 'نسخه ۰٫۱';

  @override
  String get logoutTitle => 'از حساب خارج شوید؟';

  @override
  String get logoutBody =>
      'آثار ذخیره‌شده روی حساب می‌مانند و با ورود دوباره برمی‌گردند.';

  @override
  String get logoutConfirm => 'تأیید خروج';
}
