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
  String get splashTagline =>
      'Walk through the museum from anywhere, look around and read about the artworks.';

  @override
  String get splashLoading => 'Preparing the tour and map…';

  @override
  String get splashStart => 'Start tour';

  @override
  String get splashDemoNote => 'Demo build · 360° photos of floor 1';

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
      'Drag the picture above with your finger. In the tour you can pinch to zoom, or turn on the motion sensor and move your phone.';

  @override
  String get ob2Title => 'Walk and discover';

  @override
  String get ob2Body =>
      'Tap the white arrow on the floor to move forward. Tap the white dots next to artworks to see their details.';

  @override
  String get ob2Enter => 'Enter the museum';

  @override
  String get loginTitle => 'Sign in or sign up';

  @override
  String get loginBody =>
      'Enter your mobile number. We\'ll text you a 6-digit code. No password needed.';

  @override
  String get loginPhone => 'Mobile number';

  @override
  String get loginPhoneHint => '912 345 6789';

  @override
  String get loginPhoneExample =>
      'Example: 09123456789 — you can skip the leading zero';

  @override
  String get loginSend => 'Get verification code';

  @override
  String get loginTerms =>
      'By signing in you accept the terms of use and privacy policy.';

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
  String get otpResendIn => 'Resend in';

  @override
  String get otpResend => 'Resend code';

  @override
  String get otpDemoHint => 'Demo build: the code is 123456.';

  @override
  String get backToMap => 'Back to map';

  @override
  String get compass => 'Compass; tap to face north';

  @override
  String nodeSubtitle(String floor, String index, String total, String date) {
    return '$floor · Place $index of $total · Captured: $date';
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
  String mapA11y(String floor, String count) {
    return 'Map of $floor, $count photo points';
  }

  @override
  String get mapSearch => 'Search places or artworks';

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
  String get imagePending =>
      'This artwork\'s image is hidden until its license is confirmed';

  @override
  String get licensePending =>
      'License: under review (LICENSE_TODO) · source and attribution shown after approval.';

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
  String get offline => 'You\'re offline; saved places still open.';

  @override
  String placesOf(String floor) {
    return 'Places on $floor';
  }

  @override
  String get artworks => 'Artworks';

  @override
  String get statusSaved => 'Saved for offline';

  @override
  String get statusNeedsNet => 'Needs internet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get gyroSettingSub => 'Look around by turning your phone';

  @override
  String get wifiOnly => 'Download on Wi-Fi only';

  @override
  String get wifiOnlySub => 'Save mobile data';

  @override
  String get offlineCache => 'Offline storage';

  @override
  String get clear => 'Clear';

  @override
  String get cacheCleared => 'Offline storage cleared';

  @override
  String get licenses => 'Sources, attribution and licenses';

  @override
  String get showGuide => 'Show the guide again';

  @override
  String get logout => 'Sign out';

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
  String get errorNeedsWifi =>
      'This place is not saved yet and downloads are set to Wi-Fi only.';

  @override
  String get retry => 'Try again';

  @override
  String get loginValid => 'Number looks right.';

  @override
  String get loginErrEmpty => 'Enter your mobile number.';

  @override
  String get loginErrStart => 'Mobile numbers start with 9.';

  @override
  String loginErrLength(String n) {
    return 'The number needs 10 digits; $n more.';
  }

  @override
  String get loginClear => 'Clear number';

  @override
  String loginCount(String n, String total) {
    return '$n/$total';
  }

  @override
  String get otpSent => 'Verification code sent';

  @override
  String get otpAutofill => 'Demo: simulate SMS autofill';

  @override
  String get otpChecking => 'Checking code…';

  @override
  String otpWrong(String n) {
    return 'Wrong code. $n tries left.';
  }

  @override
  String get otpLocked => 'No tries left. Request a new code.';

  @override
  String get otpAuto =>
      'Enter the code; it\'s checked automatically after the sixth digit.';

  @override
  String otpTriesLeft(String n) {
    return '$n tries left';
  }

  @override
  String get otpWelcome => 'Welcome!';

  @override
  String get otpWelcomeBody =>
      'Your account is verified. Places you\'ve seen and artworks you save stay on this account.';

  @override
  String get previous => 'Previous';

  @override
  String get nextOrTry => 'Next (or try it first)';

  @override
  String get obPracticeLabel => 'Practice panorama; drag or use the buttons';

  @override
  String get obLookDone => 'Great! That\'s it.';

  @override
  String get lookLeft => 'Look left';

  @override
  String get lookRight => 'Look right';

  @override
  String get walkForward => 'Move forward';

  @override
  String get obWalkDone => 'You reached the next place';

  @override
  String get loadingPlace => 'Loading place…';

  @override
  String get movingToNext => 'Moving to the next place';

  @override
  String get coachArrow => 'Tap the arrow to move forward';

  @override
  String get gotIt => 'Got it';

  @override
  String get fullscreen => 'Full screen';

  @override
  String get showControls => 'Show controls';

  @override
  String get closeArtwork => 'Close artwork details';

  @override
  String zoomToast(String z) {
    return 'Zoom ×$z';
  }

  @override
  String get gyroOnToast => 'Motion sensor on; move your phone';

  @override
  String get gyroOffToast => 'Motion sensor off';

  @override
  String get facingNorth => 'Facing north';

  @override
  String get searchPlaces => 'Search places';

  @override
  String get closeToTour => 'Close and return to tour';

  @override
  String get textBigger => 'Larger text';

  @override
  String get textSmaller => 'Smaller text';

  @override
  String get showInTour => 'Show in tour';

  @override
  String get readMore => 'Read more';

  @override
  String get less => 'Less';

  @override
  String get fullPage => 'Full page';

  @override
  String get collapse => 'Collapse';

  @override
  String get expand => 'Expand';

  @override
  String get licensePendingShort => 'License: pending review (LICENSE_TODO)';

  @override
  String get savedAdded => 'Added to my collection';

  @override
  String get savedRemoved => 'Removed from my collection';

  @override
  String get saveToCollection => 'Save to my collection';

  @override
  String get lastPlace => 'Your last place';

  @override
  String get resumeHere => 'Continue from here';

  @override
  String get typeArtwork => 'Artwork';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get recentSearches => 'Recent searches:';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get searchResults => 'Search results';

  @override
  String itemCount(String n) {
    return '$n items';
  }

  @override
  String get statusOnline => 'Online';

  @override
  String get loading => 'Loading';

  @override
  String noResultsFor(String q) {
    return 'No results for “$q”';
  }

  @override
  String get noResultsHint =>
      'Check the spelling or search for a gallery name.';

  @override
  String get backLabel => 'Back';

  @override
  String get tourAndData => 'Tour and data';

  @override
  String get gyroOnShort => 'Motion sensor on';

  @override
  String get wifiOnlyOn => 'Downloads on Wi-Fi only';

  @override
  String get wifiOnlyOff => 'Mobile data downloads allowed';

  @override
  String get calmMotion => 'Reduce motion';

  @override
  String get calmMotionSub => 'Gentle moves, no zoom';

  @override
  String get calmOn => 'Animations reduced';

  @override
  String get calmOff => 'Animations normal';

  @override
  String get haptics => 'Haptic feedback';

  @override
  String get hapticsSub => 'A short buzz when moving';

  @override
  String get hapticsOn => 'Haptics on';

  @override
  String get hapticsOff => 'Haptics off';

  @override
  String get clearing => 'Clearing…';

  @override
  String get cacheEmpty => 'Empty';

  @override
  String cacheSize(String mb) {
    return '$mb MB';
  }

  @override
  String get clearConfirm => 'Clear it';

  @override
  String get cancel => 'Cancel';

  @override
  String get accountAbout => 'Account and about';

  @override
  String get appVersion => 'Version 0.1';

  @override
  String get logoutTitle => 'Log out of your account?';

  @override
  String get logoutBody =>
      'Saved artworks stay on your account and come back when you log in again.';

  @override
  String get logoutConfirm => 'Log out';
}
