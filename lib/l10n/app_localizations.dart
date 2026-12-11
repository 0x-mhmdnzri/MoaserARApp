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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('fa'),
  ];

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
  /// **'در حال آماده‌سازی تور و نقشه…'**
  String get splashLoading;

  /// No description provided for @splashStart.
  ///
  /// In fa, this message translates to:
  /// **'شروع تور'**
  String get splashStart;

  /// No description provided for @splashDemoNote.
  ///
  /// In fa, this message translates to:
  /// **'نسخه‌ی نمایشی · تصاویر ۳۶۰° طبقه‌ی ۱'**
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
  /// **'تصویر بالا را با انگشت بکشید. در تور می‌توانید با دو انگشت بزرگ‌نمایی کنید یا با روشن کردن حسگر حرکتی، گوشی را بچرخانید.'**
  String get ob1Body;

  /// No description provided for @ob2Title.
  ///
  /// In fa, this message translates to:
  /// **'قدم بزنید و کشف کنید'**
  String get ob2Title;

  /// No description provided for @ob2Body.
  ///
  /// In fa, this message translates to:
  /// **'روی پیکان سفید روی زمین بزنید تا جلو بروید. روی نقطه‌های سفید کنار آثار بزنید تا مشخصاتشان را ببینید.'**
  String get ob2Body;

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
  /// **'شماره‌ی موبایل خود را وارد کنید. یک کد ۶ رقمی برایتان پیامک می‌شود. رمز عبور لازم نیست.'**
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
  /// **'مثال: ۰۹۱۲۳۴۵۶۷۸۹ — صفر اول را لازم نیست بزنید'**
  String get loginPhoneExample;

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
  /// **'ارسال دوباره تا'**
  String get otpResendIn;

  /// No description provided for @otpResend.
  ///
  /// In fa, this message translates to:
  /// **'ارسال دوباره‌ی کد'**
  String get otpResend;

  /// No description provided for @otpDemoHint.
  ///
  /// In fa, this message translates to:
  /// **'نسخه‌ی نمایشی: کد ۱۲۳۴۵۶ است.'**
  String get otpDemoHint;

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
  /// **'{floor} · مکان {index} از {total} · عکس‌برداری: {date}'**
  String nodeSubtitle(String floor, String index, String total, String date);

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
  /// **'نقشه‌ی {floor}، {count} نقطه‌ی عکس'**
  String mapA11y(String floor, String count);

  /// No description provided for @mapSearch.
  ///
  /// In fa, this message translates to:
  /// **'جستجوی مکان یا اثر'**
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
  /// **'آفلاین هستید؛ مکان‌های ذخیره‌شده باز می‌شوند.'**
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
  /// **'ذخیره‌شده برای آفلاین'**
  String get statusSaved;

  /// No description provided for @statusNeedsNet.
  ///
  /// In fa, this message translates to:
  /// **'نیاز به اینترنت'**
  String get statusNeedsNet;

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

  /// No description provided for @gyroSettingSub.
  ///
  /// In fa, this message translates to:
  /// **'نگاه به اطراف با چرخاندن گوشی'**
  String get gyroSettingSub;

  /// No description provided for @wifiOnly.
  ///
  /// In fa, this message translates to:
  /// **'دانلود فقط با Wi-Fi'**
  String get wifiOnly;

  /// No description provided for @wifiOnlySub.
  ///
  /// In fa, this message translates to:
  /// **'صرفه‌جویی در اینترنت همراه'**
  String get wifiOnlySub;

  /// No description provided for @offlineCache.
  ///
  /// In fa, this message translates to:
  /// **'حافظه‌ی آفلاین'**
  String get offlineCache;

  /// No description provided for @clear.
  ///
  /// In fa, this message translates to:
  /// **'پاک کردن'**
  String get clear;

  /// No description provided for @cacheCleared.
  ///
  /// In fa, this message translates to:
  /// **'حافظه‌ی آفلاین پاک شد'**
  String get cacheCleared;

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

  /// No description provided for @loginValid.
  ///
  /// In fa, this message translates to:
  /// **'شماره درست است.'**
  String get loginValid;

  /// No description provided for @loginErrEmpty.
  ///
  /// In fa, this message translates to:
  /// **'شماره‌ی موبایل را وارد کنید.'**
  String get loginErrEmpty;

  /// No description provided for @loginErrStart.
  ///
  /// In fa, this message translates to:
  /// **'شماره‌ی موبایل باید با ۹ شروع شود.'**
  String get loginErrStart;

  /// No description provided for @loginErrLength.
  ///
  /// In fa, this message translates to:
  /// **'شماره باید ۱۰ رقم باشد؛ {n} رقم دیگر.'**
  String loginErrLength(String n);

  /// No description provided for @loginClear.
  ///
  /// In fa, this message translates to:
  /// **'پاک کردن شماره'**
  String get loginClear;

  /// No description provided for @loginCount.
  ///
  /// In fa, this message translates to:
  /// **'{n}/{total}'**
  String loginCount(String n, String total);

  /// No description provided for @otpSent.
  ///
  /// In fa, this message translates to:
  /// **'کد تأیید پیامک شد'**
  String get otpSent;

  /// No description provided for @otpAutofill.
  ///
  /// In fa, this message translates to:
  /// **'نمونه: شبیه‌سازی دریافت خودکار پیامک'**
  String get otpAutofill;

  /// No description provided for @otpChecking.
  ///
  /// In fa, this message translates to:
  /// **'در حال بررسی کد…'**
  String get otpChecking;

  /// No description provided for @otpWrong.
  ///
  /// In fa, this message translates to:
  /// **'کد اشتباه است. {n} تلاش دیگر دارید.'**
  String otpWrong(String n);

  /// No description provided for @otpLocked.
  ///
  /// In fa, this message translates to:
  /// **'تلاش‌ها تمام شد. یک کد جدید بگیرید.'**
  String get otpLocked;

  /// No description provided for @otpAuto.
  ///
  /// In fa, this message translates to:
  /// **'کد را وارد کنید؛ پس از رقم ششم خودکار بررسی می‌شود.'**
  String get otpAuto;

  /// No description provided for @otpTriesLeft.
  ///
  /// In fa, this message translates to:
  /// **'{n} تلاش باقی'**
  String otpTriesLeft(String n);

  /// No description provided for @otpWelcome.
  ///
  /// In fa, this message translates to:
  /// **'خوش آمدید!'**
  String get otpWelcome;

  /// No description provided for @otpWelcomeBody.
  ///
  /// In fa, this message translates to:
  /// **'حساب شما تأیید شد. مکان‌های دیده‌شده و آثار ذخیره‌شده‌تان روی همین حساب می‌ماند.'**
  String get otpWelcomeBody;

  /// No description provided for @previous.
  ///
  /// In fa, this message translates to:
  /// **'قبلی'**
  String get previous;

  /// No description provided for @nextOrTry.
  ///
  /// In fa, this message translates to:
  /// **'بعدی (یا اول امتحان کنید)'**
  String get nextOrTry;

  /// No description provided for @obPracticeLabel.
  ///
  /// In fa, this message translates to:
  /// **'پانورامای تمرینی؛ بکشید یا از دکمه‌ها استفاده کنید'**
  String get obPracticeLabel;

  /// No description provided for @obLookDone.
  ///
  /// In fa, this message translates to:
  /// **'عالی! همین است.'**
  String get obLookDone;

  /// No description provided for @lookLeft.
  ///
  /// In fa, this message translates to:
  /// **'نگاه به چپ'**
  String get lookLeft;

  /// No description provided for @lookRight.
  ///
  /// In fa, this message translates to:
  /// **'نگاه به راست'**
  String get lookRight;

  /// No description provided for @walkForward.
  ///
  /// In fa, this message translates to:
  /// **'حرکت به جلو'**
  String get walkForward;

  /// No description provided for @obWalkDone.
  ///
  /// In fa, this message translates to:
  /// **'رسیدید به مکان بعدی'**
  String get obWalkDone;

  /// No description provided for @loadingPlace.
  ///
  /// In fa, this message translates to:
  /// **'در حال بارگذاری مکان…'**
  String get loadingPlace;

  /// No description provided for @movingToNext.
  ///
  /// In fa, this message translates to:
  /// **'در حال رفتن به مکان بعدی'**
  String get movingToNext;

  /// No description provided for @coachArrow.
  ///
  /// In fa, this message translates to:
  /// **'برای جلو رفتن روی پیکان بزنید'**
  String get coachArrow;

  /// No description provided for @gotIt.
  ///
  /// In fa, this message translates to:
  /// **'فهمیدم'**
  String get gotIt;

  /// No description provided for @fullscreen.
  ///
  /// In fa, this message translates to:
  /// **'حالت تمام‌صفحه'**
  String get fullscreen;

  /// No description provided for @showControls.
  ///
  /// In fa, this message translates to:
  /// **'نمایش کنترل‌ها'**
  String get showControls;

  /// No description provided for @closeArtwork.
  ///
  /// In fa, this message translates to:
  /// **'بستن مشخصات اثر'**
  String get closeArtwork;

  /// No description provided for @zoomToast.
  ///
  /// In fa, this message translates to:
  /// **'بزرگ‌نمایی ×{z}'**
  String zoomToast(String z);

  /// No description provided for @gyroOnToast.
  ///
  /// In fa, this message translates to:
  /// **'حسگر حرکتی روشن شد؛ گوشی را بچرخانید'**
  String get gyroOnToast;

  /// No description provided for @gyroOffToast.
  ///
  /// In fa, this message translates to:
  /// **'حسگر حرکتی خاموش شد'**
  String get gyroOffToast;

  /// No description provided for @facingNorth.
  ///
  /// In fa, this message translates to:
  /// **'رو به شمال'**
  String get facingNorth;

  /// No description provided for @searchPlaces.
  ///
  /// In fa, this message translates to:
  /// **'جستجوی مکان‌ها'**
  String get searchPlaces;

  /// No description provided for @closeToTour.
  ///
  /// In fa, this message translates to:
  /// **'بستن و بازگشت به تور'**
  String get closeToTour;

  /// No description provided for @textBigger.
  ///
  /// In fa, this message translates to:
  /// **'بزرگ کردن متن'**
  String get textBigger;

  /// No description provided for @textSmaller.
  ///
  /// In fa, this message translates to:
  /// **'کوچک کردن متن'**
  String get textSmaller;

  /// No description provided for @showInTour.
  ///
  /// In fa, this message translates to:
  /// **'نمایش در تور'**
  String get showInTour;

  /// No description provided for @readMore.
  ///
  /// In fa, this message translates to:
  /// **'بیشتر بخوانید'**
  String get readMore;

  /// No description provided for @less.
  ///
  /// In fa, this message translates to:
  /// **'کمتر'**
  String get less;

  /// No description provided for @fullPage.
  ///
  /// In fa, this message translates to:
  /// **'صفحه‌ی کامل'**
  String get fullPage;

  /// No description provided for @collapse.
  ///
  /// In fa, this message translates to:
  /// **'کوچک کردن'**
  String get collapse;

  /// No description provided for @expand.
  ///
  /// In fa, this message translates to:
  /// **'بزرگ کردن'**
  String get expand;

  /// No description provided for @licensePendingShort.
  ///
  /// In fa, this message translates to:
  /// **'مجوز: در انتظار بررسی (LICENSE_TODO)'**
  String get licensePendingShort;

  /// No description provided for @savedAdded.
  ///
  /// In fa, this message translates to:
  /// **'به مجموعه‌ی من اضافه شد'**
  String get savedAdded;

  /// No description provided for @savedRemoved.
  ///
  /// In fa, this message translates to:
  /// **'از مجموعه‌ی من حذف شد'**
  String get savedRemoved;

  /// No description provided for @saveToCollection.
  ///
  /// In fa, this message translates to:
  /// **'ذخیره در مجموعه‌ی من'**
  String get saveToCollection;

  /// No description provided for @lastPlace.
  ///
  /// In fa, this message translates to:
  /// **'آخرین مکان شما'**
  String get lastPlace;

  /// No description provided for @resumeHere.
  ///
  /// In fa, this message translates to:
  /// **'ادامه از همین‌جا'**
  String get resumeHere;

  /// No description provided for @typeArtwork.
  ///
  /// In fa, this message translates to:
  /// **'اثر هنری'**
  String get typeArtwork;

  /// No description provided for @clearSearch.
  ///
  /// In fa, this message translates to:
  /// **'پاک کردن جستجو'**
  String get clearSearch;

  /// No description provided for @recentSearches.
  ///
  /// In fa, this message translates to:
  /// **'جستجوهای اخیر:'**
  String get recentSearches;

  /// No description provided for @dismiss.
  ///
  /// In fa, this message translates to:
  /// **'بستن پیام'**
  String get dismiss;

  /// No description provided for @searchResults.
  ///
  /// In fa, this message translates to:
  /// **'نتیجه‌های جستجو'**
  String get searchResults;

  /// No description provided for @itemCount.
  ///
  /// In fa, this message translates to:
  /// **'{n} مورد'**
  String itemCount(String n);

  /// No description provided for @statusOnline.
  ///
  /// In fa, this message translates to:
  /// **'آنلاین'**
  String get statusOnline;

  /// No description provided for @loading.
  ///
  /// In fa, this message translates to:
  /// **'در حال بارگذاری'**
  String get loading;

  /// No description provided for @noResultsFor.
  ///
  /// In fa, this message translates to:
  /// **'نتیجه‌ای برای «{q}» پیدا نشد'**
  String noResultsFor(String q);

  /// No description provided for @noResultsHint.
  ///
  /// In fa, this message translates to:
  /// **'املای کلمه را بررسی کنید یا نام گالری را جستجو کنید.'**
  String get noResultsHint;

  /// No description provided for @backLabel.
  ///
  /// In fa, this message translates to:
  /// **'بازگشت'**
  String get backLabel;

  /// No description provided for @tourAndData.
  ///
  /// In fa, this message translates to:
  /// **'تجربه‌ی تور و داده'**
  String get tourAndData;

  /// No description provided for @gyroOnShort.
  ///
  /// In fa, this message translates to:
  /// **'حسگر حرکتی روشن شد'**
  String get gyroOnShort;

  /// No description provided for @wifiOnlyOn.
  ///
  /// In fa, this message translates to:
  /// **'فقط با Wi-Fi دانلود می‌شود'**
  String get wifiOnlyOn;

  /// No description provided for @wifiOnlyOff.
  ///
  /// In fa, this message translates to:
  /// **'دانلود با اینترنت همراه هم مجاز شد'**
  String get wifiOnlyOff;

  /// No description provided for @calmMotion.
  ///
  /// In fa, this message translates to:
  /// **'کاهش حرکت'**
  String get calmMotion;

  /// No description provided for @calmMotionSub.
  ///
  /// In fa, this message translates to:
  /// **'جابه‌جایی نرم و بدون زوم'**
  String get calmMotionSub;

  /// No description provided for @calmOn.
  ///
  /// In fa, this message translates to:
  /// **'انیمیشن‌ها ملایم شدند'**
  String get calmOn;

  /// No description provided for @calmOff.
  ///
  /// In fa, this message translates to:
  /// **'انیمیشن‌ها عادی شدند'**
  String get calmOff;

  /// No description provided for @haptics.
  ///
  /// In fa, this message translates to:
  /// **'لرزش لمسی'**
  String get haptics;

  /// No description provided for @hapticsSub.
  ///
  /// In fa, this message translates to:
  /// **'بازخورد کوتاه هنگام حرکت'**
  String get hapticsSub;

  /// No description provided for @hapticsOn.
  ///
  /// In fa, this message translates to:
  /// **'لرزش لمسی روشن شد'**
  String get hapticsOn;

  /// No description provided for @hapticsOff.
  ///
  /// In fa, this message translates to:
  /// **'لرزش لمسی خاموش شد'**
  String get hapticsOff;

  /// No description provided for @clearing.
  ///
  /// In fa, this message translates to:
  /// **'در حال پاک کردن…'**
  String get clearing;

  /// No description provided for @cacheEmpty.
  ///
  /// In fa, this message translates to:
  /// **'خالی است'**
  String get cacheEmpty;

  /// No description provided for @cacheSize.
  ///
  /// In fa, this message translates to:
  /// **'{mb} مگابایت'**
  String cacheSize(String mb);

  /// No description provided for @clearConfirm.
  ///
  /// In fa, this message translates to:
  /// **'پاک شود'**
  String get clearConfirm;

  /// No description provided for @cancel.
  ///
  /// In fa, this message translates to:
  /// **'انصراف'**
  String get cancel;

  /// No description provided for @accountAbout.
  ///
  /// In fa, this message translates to:
  /// **'حساب و درباره'**
  String get accountAbout;

  /// No description provided for @appVersion.
  ///
  /// In fa, this message translates to:
  /// **'نسخه ۰٫۱'**
  String get appVersion;

  /// No description provided for @logoutTitle.
  ///
  /// In fa, this message translates to:
  /// **'از حساب خارج شوید؟'**
  String get logoutTitle;

  /// No description provided for @logoutBody.
  ///
  /// In fa, this message translates to:
  /// **'آثار ذخیره‌شده روی حساب می‌مانند و با ورود دوباره برمی‌گردند.'**
  String get logoutBody;

  /// No description provided for @logoutConfirm.
  ///
  /// In fa, this message translates to:
  /// **'تأیید خروج'**
  String get logoutConfirm;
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
      <String>['en', 'fa'].contains(locale.languageCode);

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
