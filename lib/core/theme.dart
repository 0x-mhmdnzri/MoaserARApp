import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Design tokens from the "Concrete & Turquoise" design canvas.
abstract final class AppColors {
  static const ground = Color(0xFF0F1113);
  static const surface = Color(0xFF1A1D21);
  static const surface2 = Color(0xFF24282D);
  static const line = Color(0xFF2A2F35);
  static const lineStrong = Color(0xFF3A4047);
  static const muted = Color(0xFF4A4F55);
  static const text = Color(0xFFF2EFE9);
  static const text2 = Color(0xFFC9C7C2);
  static const text3 = Color(0xFFA7A9AC);
  static const accent = Color(0xFF4FD1C5);
  static const warn = Color(0xFFE8B04B);
  static const scrim = Color(0xB80F1113);
  static const placeholderStripe = Color(0xFF1F2226);
  static const warnText = Color(0xFFE9D9B8);
  static const body = Color(0xFFD9D6D0);
  static const infoBg = Color(0xFF1E2328);
  static const infoBorder = Color(0xFF2E3A3F);
  static const thumbPano = Color(0xFF5A5D60);
  static const thumbFlat = Color(0xFF7A7466);
  static const mapLink = Color(0xFF6B7178);
  static const mapNode = Color(0xFF8E9196);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.ground,
    secondary: AppColors.accent,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    error: AppColors.warn,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Vazirmatn');
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.ground,
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Locale-aware digits (Persian digits under `fa`).
String fmtNum(BuildContext context, num n) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).languageCode).format(n);
