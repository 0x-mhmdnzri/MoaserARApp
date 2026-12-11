// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tehran Museum of\nContemporary Art Virtual Tour';

  @override
  String get appTitleShort => 'TMOCA VIRTUAL TOUR';

  @override
  String get splashTagline => 'Walk through the museum from anywhere, look around and read about the artworks.';

  @override
  String get splashLoading => 'Preparing the tour…';

  @override
  String get splashProgress => 'Loading progress';

  @override
  String percent(String n) {
    return '$n%';
  }

  @override
  String get splashStart => 'Start tour';

  @override
  String get splashDemoNote => 'Demo build · openly licensed sample content';

  @override
  String get logoLabel => 'Virtual tour logo';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String onboardingStep(String step, String total) {
    return 'Guide · $step of $total';
  }

  @override
  String get ob1Title => 'Look around';

  @override
  String get ob1Body =>
      'Drag on the screen to turn 360°. Pinch with two fingers to zoom, or turn on the motion sensor and move your phone.';

  @override
  String get ob1Drag => 'Drag';

  @override
  String get ob1DragSub => 'Look around';

  @override
  String get ob1Pinch => 'Two fingers';

  @override
  String get ob1PinchSub => 'Zoom';

  @override
  String get ob1Gyro => 'Gyroscope';

  @override
  String get ob1GyroSub => 'Turn the phone';

  @override
  String get ob2Title => 'Walk and discover';

  @override
  String get ob2Body =>
      'Tap the arrows to move to the next place. White dots sit on artworks; tap them to read about the work. The map at the bottom shows where you are.';

  @override
  String get ob2Arrow => 'Move arrow';

  @override
  String get ob2Dot => 'Artwork dot';

  @override
  String get ob2Enter => 'Enter the museum';

  @override
  String get loginTitle => 'Sign in or sign up';

  @override
  String get loginBody => 'Enter your mobile number. We\'ll text you a 6-digit verification code.';

  @override
  String get loginPhone => 'Mobile number';

  @override
  String get loginPhoneHint => '912 345 6789';

  @override
  String get loginPhoneExample => 'Example: 09123456789 (leading zero optional)';

  @override
  String get loginPhoneError => 'The number must start with 9 or 09 and have 10 or 11 digits.';

  @override
  String get loginSend => 'Get verification code';

  @override
  String get loginTerms => 'By signing in you accept the terms of use and privacy policy.';

  @override
  String get otpBack => 'Back and edit number';

  @override
  String get otpTitle => 'Enter the verification code';

  @override
  String otpBody(String phone) {
    return 'A 6-digit code was texted to $phone.';
  }

  @override
  String get otpEdit => 'Edit number';

  @override
  String get otpLabel => '6-digit verification code';

  @override
  String otpResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get otpResend => 'Resend';

  @override
  String get otpResent => 'Code sent again (demo: 123456).';

  @override
  String get otpDemoHint => 'Demo build: the code is 123456.';

  @override
  String get otpError => 'The code is not correct.';

  @override
  String get otpVerify => 'Verify and sign in';

  @override
  String get backToMap => 'Back to map';

  @override
  String get compass => 'Compass; tap to face north';

  @override
  String nodeSubtitle(String floor, String date) {
    return '$floor · captured: $date';
  }

  @override
  String get dateTodo => '[date — TODO]';

  @override
  String get settings => 'Settings and account';

  @override
  String floorN(String n) {
    return 'Floor $n';
  }

  @override
  String get floor => 'Floor';

  @override
  String get badge360 => '360°';

  @override
  String get photo360 => '360° photo';

  @override
  String get badgeFlat => 'Flat photo';

  @override
  String get gyro => 'Motion sensor';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String goTo(String label) {
    return 'Go to $label';
  }

  @override
  String artworkInfo(String title) {
    return 'Artwork info: $title';
  }

  @override
  String get map => 'Map';

  @override
  String get mapLabel => 'Map; tap to see all photo points';

  @override
  String mapA11y(String floor) {
    return '$floor map with captured routes';
  }

  @override
  String get mapSearch => 'Search the museum';

  @override
  String get routeLegend => 'Captured route';

  @override
  String get preview => 'Preview';

  @override
  String artCount(String n) {
    return '$n artworks';
  }

  @override
  String get noArt => 'No artworks';

  @override
  String get enterTour => 'Enter 360° tour';

  @override
  String get enterFlat => 'View photo';

  @override
  String attribution(String author, String license) {
    return 'Image: $author · $license';
  }

  @override
  String get close => 'Close';

  @override
  String get artworkDetails => 'Artwork details';

  @override
  String get descLang => 'Description language';

  @override
  String yearLabel(String year) {
    return 'Year: $year';
  }

  @override
  String get imagePending => 'This artwork\'s image is hidden until its license is confirmed';

  @override
  String get licensePending => 'License: under review (LICENSE_TODO) · source and attribution shown after approval.';

  @override
  String licenseLine(String license, String attribution) {
    return 'License: $license · $attribution';
  }

  @override
  String get back => 'Back to tour';

  @override
  String get exploreTitle => 'Places and artworks';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search places, artworks or artists';

  @override
  String get floorSelect => 'Choose floor';

  @override
  String get offline => 'You are offline. Saved places are still available.';

  @override
  String placesOf(String floor) {
    return 'Places on $floor';
  }

  @override
  String get artworks => 'Artworks';

  @override
  String get statusSaved => 'Saved';

  @override
  String get statusNeedsNet => 'Needs internet';

  @override
  String get licenseWaiting => 'License pending';

  @override
  String get noResults => 'Nothing found.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get displayData => 'Display and data';

  @override
  String get gyroSetting => 'Motion sensor (gyroscope)';

  @override
  String get gyroSettingSub => 'Look around by turning your phone';

  @override
  String get wifiOnly => 'Download on Wi-Fi only';

  @override
  String get wifiOnlySub => 'Large panoramas download only on Wi-Fi';

  @override
  String get offlineCache => 'Offline storage';

  @override
  String get offlineCacheSub => 'Visited places';

  @override
  String get clear => 'Clear';

  @override
  String get cacheCleared => 'Offline storage cleared.';

  @override
  String get about => 'About';

  @override
  String get licenses => 'Sources, attribution and licenses';

  @override
  String get showGuide => 'Show the guide again';

  @override
  String get logout => 'Sign out';

  @override
  String versionLine(String version) {
    return 'Version 0.1 · tour version: $version\nImages from openly licensed sources; full list under licenses.';
  }

  @override
  String get contentLicenses => 'Tour content';

  @override
  String get softwareLicenses => 'Software library licenses';

  @override
  String get licenseTodoTitle => 'License review pending';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorTour => 'The tour file could not be read or is corrupt.';

  @override
  String get errorImage => 'This place\'s image is not available.';

  @override
  String get errorNeedsWifi => 'This place is not saved yet and downloads are set to Wi-Fi only.';

  @override
  String get retry => 'Try again';
}
