import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('fa')];

  /// No description provided for @appTitle.
  ///
  /// In fa, this message translates to:
  /// **'تور مجازی\nموزه هنرهای معاصر تهران'**
  String get appTitle;

  /// No description provided for @appTitleShort.
  ///
  /// In fa, this message translates to:
  /// **'TMOCA VIRTUAL TOUR'**
  String get appTitleShort;

  /// No description provided for @splashTagline.
  ///
  /// In fa, this message translates to:
  /// **'از هر جا در موزه قدم بزنید، به اطراف نگاه کنید و درباره‌ی آثار بخوانید.'**
  String get splashTagline;

  /// No description provided for @splashLoading.
  ///
  /// In fa, this message translates to:
  /// **'در حال آماده‌سازی تور…'**
  String get splashLoading;

  /// No description provided for @splashProgress.
  ///
  /// In fa, this message translates to:
  /// **'پیشرفت بارگذاری'**
  String get splashProgress;

  /// No description provided for @percent.
  ///
  /// In fa, this message translates to:
  /// **'{n}٪'**
  String percent(String n);

  /// No description provided for @splashStart.
  ///
  /// In fa, this message translates to:
  /// **'شروع تور'**
  String get splashStart;

  /// No description provided for @splashDemoNote.
  ///
  /// In fa, this message translates to:
  /// **'نسخه‌ی نمایشی · محتوای نمونه با مجوز آزاد'**
  String get splashDemoNote;

  /// No description provided for @logoLabel.
  ///
  /// In fa, this message translates to:
  /// **'نشان تور مجازی'**
  String get logoLabel;

  /// No description provided for @skip.
  ///
  /// In fa, this message translates to:
  /// **'رد کردن'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In fa, this message translates to:
  /// **'بعدی'**
  String get next;

  /// No description provided for @onboardingStep.
  ///
  /// In fa, this message translates to:
  /// **'راهنما · {step} از {total}'**
  String onboardingStep(String step, String total);

  /// No description provided for @ob1Title.
  ///
  /// In fa, this message translates to:
  /// **'به اطراف نگاه کنید'**
  String get ob1Title;

  /// No description provided for @ob1Body.
  ///
  /// In fa, this message translates to:
  /// **'انگشت خود را روی صفحه بکشید تا ۳۶۰ درجه بچرخید. با دو انگشت بزرگ‌نمایی کنید، یا حسگر حرکتی را روشن کنید و گوشی را بچرخانید.'**
  String get ob1Body;

  /// No description provided for @ob1Drag.
  ///
  /// In fa, this message translates to:
  /// **'کشیدن'**
  String get ob1Drag;

  /// No description provided for @ob1DragSub.
  ///
  /// In fa, this message translates to:
  /// **'نگاه به اطراف'**
  String get ob1DragSub;

  /// No description provided for @ob1Pinch.
  ///
  /// In fa, this message translates to:
  /// **'دو انگشت'**
  String get ob1Pinch;

  /// No description provided for @ob1PinchSub.
  ///
  /// In fa, this message translates to:
  /// **'بزرگ‌نمایی'**
  String get ob1PinchSub;

  /// No description provided for @ob1Gyro.
  ///
  /// In fa, this message translates to:
  /// **'ژیروسکوپ'**
  String get ob1Gyro;

  /// No description provided for @ob1GyroSub.
  ///
  /// In fa, this message translates to:
  /// **'چرخش گوشی'**
  String get ob1GyroSub;

  /// No description provided for @ob2Title.
  ///
  /// In fa, this message translates to:
  /// **'قدم بزنید و کشف کنید'**
  String get ob2Title;

  /// No description provided for @ob2Body.
  ///
  /// In fa, this message translates to:
  /// **'روی پیکان‌ها بزنید تا به مکان بعدی بروید. نقطه‌های سفید روی آثار هنری هستند؛ برای خواندن مشخصات اثر روی آن‌ها بزنید. نقشه‌ی پایین صفحه جای شما را نشان می‌دهد.'**
  String get ob2Body;

  /// No description provided for @ob2Arrow.
  ///
  /// In fa, this message translates to:
  /// **'پیکان حرکت'**
  String get ob2Arrow;

  /// No description provided for @ob2Dot.
  ///
  /// In fa, this message translates to:
  /// **'نقطه‌ی اثر'**
  String get ob2Dot;

  /// No description provided for @ob2Enter.
  ///
  /// In fa, this message translates to:
  /// **'ورود به موزه'**
  String get ob2Enter;

  /// No description provided for @loginTitle.
  ///
  /// In fa, this message translates to:
  /// **'ورود یا ثبت‌نام'**
  String get loginTitle;

  /// No description provided for @loginBody.
  ///
  /// In fa, this message translates to:
  /// **'شماره‌ی موبایل خود را وارد کنید. یک کد تأیید ۶ رقمی برایتان پیامک می‌شود.'**
  String get loginBody;

  /// No description provided for @loginPhone.
  ///
  /// In fa, this message translates to:
  /// **'شماره‌ی موبایل'**
  String get loginPhone;

  /// No description provided for @loginPhoneHint.
  ///
  /// In fa, this message translates to:
  /// **'912 345 6789'**
  String get loginPhoneHint;

  /// No description provided for @loginPhoneExample.
  ///
  /// In fa, this message translates to:
  /// **'مثال: ۰۹۱۲۳۴۵۶۷۸۹ (صفر اول لازم نیست)'**
  String get loginPhoneExample;

  /// No description provided for @loginPhoneError.
  ///
  /// In fa, this message translates to:
  /// **'شماره‌ی موبایل باید با ۹ یا ۰۹ شروع شود و ۱۰ یا ۱۱ رقم باشد.'**
  String get loginPhoneError;

  /// No description provided for @loginSend.
  ///
  /// In fa, this message translates to:
  /// **'دریافت کد تأیید'**
  String get loginSend;

  /// No description provided for @loginTerms.
  ///
  /// In fa, this message translates to:
  /// **'با ورود، شرایط استفاده و حریم خصوصی را می‌پذیرید.'**
  String get loginTerms;

  /// No description provided for @otpBack.
  ///
  /// In fa, this message translates to:
  /// **'بازگشت و ویرایش شماره'**
  String get otpBack;

  /// No description provided for @otpTitle.
  ///
  /// In fa, this message translates to:
  /// **'کد تأیید را وارد کنید'**
  String get otpTitle;

  /// No description provided for @otpBody.
  ///
  /// In fa, this message translates to:
  /// **'کد ۶ رقمی به شماره‌ی {phone} پیامک شد.'**
  String otpBody(String phone);

  /// No description provided for @otpEdit.
  ///
  /// In fa, this message translates to:
  /// **'ویرایش شماره'**
  String get otpEdit;

  /// No description provided for @otpLabel.
  ///
  /// In fa, this message translates to:
  /// **'کد تأیید ۶ رقمی'**
  String get otpLabel;

  /// No description provided for @otpResendIn.
  ///
  /// In fa, this message translates to:
  /// **'ارسال دوباره‌ی کد تا {time}'**
  String otpResendIn(String time);

  /// No description provided for @otpResend.
  ///
  /// In fa, this message translates to:
  /// **'ارسال دوباره'**
  String get otpResend;

  /// No description provided for @otpResent.
  ///
  /// In fa, this message translates to:
  /// **'کد دوباره ارسال شد (نسخه‌ی نمایشی: ۱۲۳۴۵۶).'**
  String get otpResent;

  /// No description provided for @otpDemoHint.
  ///
  /// In fa, this message translates to:
  /// **'نسخه‌ی نمایشی: کد ۱۲۳۴۵۶ است.'**
  String get otpDemoHint;

  /// No description provided for @otpError.
  ///
  /// In fa, this message translates to:
  /// **'کد واردشده درست نیست.'**
  String get otpError;

  /// No description provided for @otpVerify.
  ///
  /// In fa, this message translates to:
  /// **'تأیید و ورود'**
  String get otpVerify;

  /// No description provided for @backToMap.
  ///
  /// In fa, this message translates to:
  /// **'بازگشت به نقشه'**
  String get backToMap;

  /// No description provided for @compass.
  ///
  /// In fa, this message translates to:
  /// **'قطب‌نما؛ برای رو به شمال بزنید'**
  String get compass;

  /// No description provided for @nodeSubtitle.
  ///
  /// In fa, this message translates to:
  /// **'{floor} · عکس‌برداری: {date}'**
  String nodeSubtitle(String floor, String date);

  /// No description provided for @dateTodo.
  ///
  /// In fa, this message translates to:
  /// **'[تاریخ — TODO]'**
  String get dateTodo;

  /// No description provided for @settings.
  ///
  /// In fa, this message translates to:
  /// **'تنظیمات و حساب کاربری'**
  String get settings;

  /// No description provided for @floorN.
  ///
  /// In fa, this message translates to:
  /// **'طبقه {n}'**
  String floorN(String n);

  /// No description provided for @floor.
  ///
  /// In fa, this message translates to:
  /// **'طبقه'**
  String get floor;

  /// No description provided for @badge360.
  ///
  /// In fa, this message translates to:
  /// **'۳۶۰°'**
  String get badge360;

  /// No description provided for @photo360.
  ///
  /// In fa, this message translates to:
  /// **'عکس ۳۶۰°'**
  String get photo360;

  /// No description provided for @badgeFlat.
  ///
  /// In fa, this message translates to:
  /// **'عکس تخت'**
  String get badgeFlat;

  /// No description provided for @gyro.
  ///
  /// In fa, this message translates to:
  /// **'حسگر حرکتی'**
  String get gyro;

  /// No description provided for @zoomIn.
  ///
  /// In fa, this message translates to:
  /// **'بزرگ‌نمایی'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In fa, this message translates to:
  /// **'کوچک‌نمایی'**
  String get zoomOut;

  /// No description provided for @goTo.
  ///
  /// In fa, this message translates to:
  /// **'رفتن به {label}'**
  String goTo(String label);

  /// No description provided for @artworkInfo.
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات اثر: {title}'**
  String artworkInfo(String title);

  /// No description provided for @map.
  ///
  /// In fa, this message translates to:
  /// **'نقشه'**
  String get map;

  /// No description provided for @mapLabel.
  ///
  /// In fa, this message translates to:
  /// **'نقشه؛ برای دیدن همه‌ی نقاط عکس بزنید'**
  String get mapLabel;

  /// No description provided for @mapA11y.
  ///
  /// In fa, this message translates to:
  /// **'نقشه‌ی {floor} با مسیرهای عکس‌برداری‌شده'**
  String mapA11y(String floor);

  /// No description provided for @mapSearch.
  ///
  /// In fa, this message translates to:
  /// **'جستجو در موزه'**
  String get mapSearch;

  /// No description provided for @routeLegend.
  ///
  /// In fa, this message translates to:
  /// **'مسیر عکس‌برداری‌شده'**
  String get routeLegend;

  /// No description provided for @preview.
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نمایش'**
  String get preview;

  /// No description provided for @artCount.
  ///
  /// In fa, this message translates to:
  /// **'{n} اثر'**
  String artCount(String n);

  /// No description provided for @noArt.
  ///
  /// In fa, this message translates to:
  /// **'بدون اثر'**
  String get noArt;

  /// No description provided for @enterTour.
  ///
  /// In fa, this message translates to:
  /// **'ورود به تور ۳۶۰°'**
  String get enterTour;

  /// No description provided for @enterFlat.
  ///
  /// In fa, this message translates to:
  /// **'مشاهده‌ی عکس'**
  String get enterFlat;

  /// No description provided for @attribution.
  ///
  /// In fa, this message translates to:
  /// **'تصویر: {author} · {license}'**
  String attribution(String author, String license);

  /// No description provided for @close.
  ///
  /// In fa, this message translates to:
  /// **'بستن'**
  String get close;

  /// No description provided for @artworkDetails.
  ///
  /// In fa, this message translates to:
  /// **'مشخصات اثر'**
  String get artworkDetails;

  /// No description provided for @descLang.
  ///
  /// In fa, this message translates to:
  /// **'زبان توضیحات'**
  String get descLang;

  /// No description provided for @yearLabel.
  ///
  /// In fa, this message translates to:
  /// **'سال: {year}'**
  String yearLabel(String year);

  /// No description provided for @imagePending.
  ///
  /// In fa, this message translates to:
  /// **'تصویر این اثر تا تأیید مجوز نمایش داده نمی‌شود'**
  String get imagePending;

  /// No description provided for @licensePending.
  ///
  /// In fa, this message translates to:
  /// **'مجوز: در انتظار بررسی (LICENSE_TODO) · منبع و انتساب پس از تأیید نمایش داده می‌شود.'**
  String get licensePending;

  /// No description provided for @licenseLine.
  ///
  /// In fa, this message translates to:
  /// **'مجوز: {license} · {attribution}'**
  String licenseLine(String license, String attribution);

  /// No description provided for @back.
  ///
  /// In fa, this message translates to:
  /// **'بازگشت به تور'**
  String get back;

  /// No description provided for @exploreTitle.
  ///
  /// In fa, this message translates to:
  /// **'مکان‌ها و آثار'**
  String get exploreTitle;

  /// No description provided for @search.
  ///
  /// In fa, this message translates to:
  /// **'جستجو'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In fa, this message translates to:
  /// **'جستجوی مکان، اثر یا هنرمند'**
  String get searchHint;

  /// No description provided for @floorSelect.
  ///
  /// In fa, this message translates to:
  /// **'انتخاب طبقه'**
  String get floorSelect;

  /// No description provided for @offline.
  ///
  /// In fa, this message translates to:
  /// **'آفلاین هستید. مکان‌های ذخیره‌شده در دسترس‌اند.'**
  String get offline;

  /// No description provided for @placesOf.
  ///
  /// In fa, this message translates to:
  /// **'مکان‌های {floor}'**
  String placesOf(String floor);

  /// No description provided for @artworks.
  ///
  /// In fa, this message translates to:
  /// **'آثار'**
  String get artworks;

  /// No description provided for @statusSaved.
  ///
  /// In fa, this message translates to:
  /// **'ذخیره‌شده'**
  String get statusSaved;

  /// No description provided for @statusNeedsNet.
  ///
  /// In fa, this message translates to:
  /// **'نیاز به اینترنت'**
  String get statusNeedsNet;

  /// No description provided for @licenseWaiting.
  ///
  /// In fa, this message translates to:
  /// **'مجوز در انتظار'**
  String get licenseWaiting;

  /// No description provided for @noResults.
  ///
  /// In fa, this message translates to:
  /// **'موردی پیدا نشد.'**
  String get noResults;

  /// No description provided for @settingsTitle.
  ///
  /// In fa, this message translates to:
  /// **'تنظیمات'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In fa, this message translates to:
  /// **'زبان'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In fa, this message translates to:
  /// **'زبان برنامه'**
  String get appLanguage;

  /// No description provided for @displayData.
  ///
  /// In fa, this message translates to:
  /// **'نمایش و داده'**
  String get displayData;

  /// No description provided for @gyroSetting.
  ///
  /// In fa, this message translates to:
  /// **'حسگر حرکتی (ژیروسکوپ)'**
  String get gyroSetting;

  /// No description provided for @gyroSettingSub.
  ///
  /// In fa, this message translates to:
  /// **'با چرخاندن گوشی به اطراف نگاه کنید'**
  String get gyroSettingSub;

  /// No description provided for @wifiOnly.
  ///
  /// In fa, this message translates to:
  /// **'دانلود فقط با Wi-Fi'**
  String get wifiOnly;

  /// No description provided for @wifiOnlySub.
  ///
  /// In fa, this message translates to:
  /// **'پانوراماهای بزرگ فقط روی Wi-Fi دریافت شوند'**
  String get wifiOnlySub;

  /// No description provided for @offlineCache.
  ///
  /// In fa, this message translates to:
  /// **'حافظه‌ی آفلاین'**
  String get offlineCache;

  /// No description provided for @offlineCacheSub.
  ///
  /// In fa, this message translates to:
  /// **'مکان‌های دیده‌شده'**
  String get offlineCacheSub;

  /// No description provided for @clear.
  ///
  /// In fa, this message translates to:
  /// **'پاک کردن'**
  String get clear;

  /// No description provided for @cacheCleared.
  ///
  /// In fa, this message translates to:
  /// **'حافظه‌ی آفلاین پاک شد.'**
  String get cacheCleared;

  /// No description provided for @about.
  ///
  /// In fa, this message translates to:
  /// **'درباره'**
  String get about;

  /// No description provided for @licenses.
  ///
  /// In fa, this message translates to:
  /// **'منابع، انتساب و مجوزها'**
  String get licenses;

  /// No description provided for @showGuide.
  ///
  /// In fa, this message translates to:
  /// **'نمایش دوباره‌ی راهنما'**
  String get showGuide;

  /// No description provided for @logout.
  ///
  /// In fa, this message translates to:
  /// **'خروج از حساب'**
  String get logout;

  /// No description provided for @versionLine.
  ///
  /// In fa, this message translates to:
  /// **'نسخه ۰٫۱ · نسخه‌ی تور: {version}\nتصاویر از منابع با مجوز آزاد؛ فهرست کامل در بخش مجوزها.'**
  String versionLine(String version);

  /// No description provided for @contentLicenses.
  ///
  /// In fa, this message translates to:
  /// **'محتوای تور'**
  String get contentLicenses;

  /// No description provided for @softwareLicenses.
  ///
  /// In fa, this message translates to:
  /// **'مجوز کتابخانه‌های نرم‌افزاری'**
  String get softwareLicenses;

  /// No description provided for @licenseTodoTitle.
  ///
  /// In fa, this message translates to:
  /// **'در انتظار بررسی مجوز'**
  String get licenseTodoTitle;

  /// No description provided for @errorTitle.
  ///
  /// In fa, this message translates to:
  /// **'مشکلی پیش آمد'**
  String get errorTitle;

  /// No description provided for @errorTour.
  ///
  /// In fa, this message translates to:
  /// **'فایل تور خوانده نشد یا خراب است.'**
  String get errorTour;

  /// No description provided for @errorImage.
  ///
  /// In fa, this message translates to:
  /// **'تصویر این مکان در دسترس نیست.'**
  String get errorImage;

  /// No description provided for @errorNeedsWifi.
  ///
  /// In fa, this message translates to:
  /// **'این مکان هنوز ذخیره نشده و دانلود فقط با Wi-Fi مجاز است.'**
  String get errorNeedsWifi;

  /// No description provided for @retry.
  ///
  /// In fa, this message translates to:
  /// **'تلاش دوباره'**
  String get retry;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
