import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Design tokens from the "TMOCA virtual tour app design" canvas
/// (ui-ux-pro-max: Museum/Gallery → Minimalism & Swiss, gallery black + white).
/// Actions are white-on-black; [here] only marks "you are here" and 360° content.
abstract final class AppColors {
  static const ground = Color(0xFF0A0A0B);
  static const surface = Color(0xFF18181B);
  static const surface2 = Color(0xFF27272A);
  static const line = Color(0xFF303036);
  static const lineStrong = Color(0xFF3F3F46);
  static const handle = Color(0xFF52525B);
  static const text = Color(0xFFFAFAFA);
  static const text2 = Color(0xFFD4D4D8);
  static const text3 = Color(0xFFA1A1AA);
  static const muted = Color(0xFF8E8E96);
  static const disabled = Color(0xFF71717A);
  static const body = Color(0xFFE4E4E7);
  static const here = Color(0xFF2DD4BF);
  static const warn = Color(0xFFE8B04B);
  static const warnText = Color(0xFFE9D9B8);
  static const danger = Color(0xFFF28B7D);
  static const north = Color(0xFFF26B5B);
  static const route = Color(0xFF3E8FD6);
  static const scrim = Color(0xC70F1113);
  static const scrimStrong = Color(0xD90F1113);
  static const barrier = Color(0x9908090A);
  static const viewerBg = Color(0xFF202023);
  static const mapBg = Color(0xFF111113);
  static const mapRoom = Color(0xFF202429);
  static const mapWall = Color(0xFF5F5F69);
  static const stripe = Color(0xFF1C1C1F);
  static const thumbPano = Color(0xFF5A5D60);
  static const thumbFlat = Color(0xFF7A7466);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.text,
    onPrimary: AppColors.ground,
    secondary: AppColors.here,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    error: AppColors.danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Vazirmatn');
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.ground,
    // Design: pressed = 72% opacity, no ripple.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.text),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.text),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent, elevation: 0),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Locale-aware digits (Persian digits under `fa`).
String fmtNum(BuildContext context, num n) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).languageCode).format(n);

/// Digits only, in the current locale's script: phone numbers, codes, timers.
String fmtDigits(BuildContext context, String s) {
  if (Localizations.localeOf(context).languageCode != 'fa') return s;
  return String.fromCharCodes(s.runes.map((r) => r >= 0x30 && r <= 0x39 ? r - 0x30 + 0x06F0 : r));
}
