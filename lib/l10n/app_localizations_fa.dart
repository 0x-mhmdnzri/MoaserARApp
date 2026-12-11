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
  String get splashTagline => 'از هر جا در موزه قدم بزنید، به اطراف نگاه کنید و درباره‌ی آثار بخوانید.';

  @override
  String get splashLoading => 'در حال آماده‌سازی تور…';

  @override
  String get splashProgress => 'پیشرفت بارگذاری';

  @override
  String percent(String n) {
    return '$n٪';
  }

  @override
  String get splashStart => 'شروع تور';

  @override
  String get splashDemoNote => 'نسخه‌ی نمایشی · محتوای نمونه با مجوز آزاد';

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
      'انگشت خود را روی صفحه بکشید تا ۳۶۰ درجه بچرخید. با دو انگشت بزرگ‌نمایی کنید، یا حسگر حرکتی را روشن کنید و گوشی را بچرخانید.';

  @override
  String get ob1Drag => 'کشیدن';

  @override
  String get ob1DragSub => 'نگاه به اطراف';

  @override
  String get ob1Pinch => 'دو انگشت';

  @override
  String get ob1PinchSub => 'بزرگ‌نمایی';

  @override
  String get ob1Gyro => 'ژیروسکوپ';

  @override
  String get ob1GyroSub => 'چرخش گوشی';

  @override
  String get ob2Title => 'قدم بزنید و کشف کنید';

  @override
  String get ob2Body =>
      'روی پیکان‌ها بزنید تا به مکان بعدی بروید. نقطه‌های سفید روی آثار هنری هستند؛ برای خواندن مشخصات اثر روی آن‌ها بزنید. نقشه‌ی پایین صفحه جای شما را نشان می‌دهد.';

  @override
  String get ob2Arrow => 'پیکان حرکت';

  @override
  String get ob2Dot => 'نقطه‌ی اثر';

  @override
  String get ob2Enter => 'ورود به موزه';

  @override
  String get loginTitle => 'ورود یا ثبت‌نام';

  @override
  String get loginBody => 'شماره‌ی موبایل خود را وارد کنید. یک کد تأیید ۶ رقمی برایتان پیامک می‌شود.';

  @override
  String get loginPhone => 'شماره‌ی موبایل';

  @override
  String get loginPhoneHint => '912 345 6789';

  @override
  String get loginPhoneExample => 'مثال: ۰۹۱۲۳۴۵۶۷۸۹ (صفر اول لازم نیست)';

  @override
  String get loginPhoneError => 'شماره‌ی موبایل باید با ۹ یا ۰۹ شروع شود و ۱۰ یا ۱۱ رقم باشد.';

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
  String otpResendIn(String time) {
    return 'ارسال دوباره‌ی کد تا $time';
  }

  @override
  String get otpResend => 'ارسال دوباره';

  @override
  String get otpResent => 'کد دوباره ارسال شد (نسخه‌ی نمایشی: ۱۲۳۴۵۶).';

  @override
  String get otpDemoHint => 'نسخه‌ی نمایشی: کد ۱۲۳۴۵۶ است.';

  @override
  String get otpError => 'کد واردشده درست نیست.';

  @override
  String get otpVerify => 'تأیید و ورود';

  @override
  String get backToMap => 'بازگشت به نقشه';

  @override
  String get compass => 'قطب‌نما؛ برای رو به شمال بزنید';

  @override
  String nodeSubtitle(String floor, String date) {
    return '$floor · عکس‌برداری: $date';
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
  String mapA11y(String floor) {
    return 'نقشه‌ی $floor با مسیرهای عکس‌برداری‌شده';
  }

  @override
  String get mapSearch => 'جستجو در موزه';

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
  String get licensePending => 'مجوز: در انتظار بررسی (LICENSE_TODO) · منبع و انتساب پس از تأیید نمایش داده می‌شود.';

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
  String get offline => 'آفلاین هستید. مکان‌های ذخیره‌شده در دسترس‌اند.';

  @override
  String placesOf(String floor) {
    return 'مکان‌های $floor';
  }

  @override
  String get artworks => 'آثار';

  @override
  String get statusSaved => 'ذخیره‌شده';

  @override
  String get statusNeedsNet => 'نیاز به اینترنت';

  @override
  String get licenseWaiting => 'مجوز در انتظار';

  @override
  String get noResults => 'موردی پیدا نشد.';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get language => 'زبان';

  @override
  String get appLanguage => 'زبان برنامه';

  @override
  String get displayData => 'نمایش و داده';

  @override
  String get gyroSetting => 'حسگر حرکتی (ژیروسکوپ)';

  @override
  String get gyroSettingSub => 'با چرخاندن گوشی به اطراف نگاه کنید';

  @override
  String get wifiOnly => 'دانلود فقط با Wi-Fi';

  @override
  String get wifiOnlySub => 'پانوراماهای بزرگ فقط روی Wi-Fi دریافت شوند';

  @override
  String get offlineCache => 'حافظه‌ی آفلاین';

  @override
  String get offlineCacheSub => 'مکان‌های دیده‌شده';

  @override
  String get clear => 'پاک کردن';

  @override
  String get cacheCleared => 'حافظه‌ی آفلاین پاک شد.';

  @override
  String get about => 'درباره';

  @override
  String get licenses => 'منابع، انتساب و مجوزها';

  @override
  String get showGuide => 'نمایش دوباره‌ی راهنما';

  @override
  String get logout => 'خروج از حساب';

  @override
  String versionLine(String version) {
    return 'نسخه ۰٫۱ · نسخه‌ی تور: $version\nتصاویر از منابع با مجوز آزاد؛ فهرست کامل در بخش مجوزها.';
  }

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
  String get errorNeedsWifi => 'این مکان هنوز ذخیره نشده و دانلود فقط با Wi-Fi مجاز است.';

  @override
  String get retry => 'تلاش دوباره';
}
