import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tokens from `brew_caf_design_system.md` (light theme).
class AppColors {
  static const primary = Color(0xFF553722);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF6F4E37);
  static const onPrimaryContainer = Color(0xFFEEC1A4);
  static const secondary = Color(0xFF6D5B4F);
  static const secondaryContainer = Color(0xFFF7DECF);
  static const onSecondaryContainer = Color(0xFF736155);
  static const background = Color(0xFFFFF8F5);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFFBF2EE);
  static const surfaceContainer = Color(0xFFF5ECE8);
  static const surfaceHigh = Color(0xFFEFE6E3);
  static const surfaceHighest = Color(0xFFE9E1DD);
  static const onSurface = Color(0xFF1E1B19);
  static const onSurfaceVariant = Color(0xFF50453E);
  static const outline = Color(0xFF82746D);
  static const outlineVariant = Color(0xFFD4C3BA);
  static const star = Color(0xFFD48C2A);
  static const success = Color(0xFF2E6F40);
  static const warning = Color(0xFFB25E09);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
}

class AppRadius {
  static const sm = 8.0;
  static const base = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 28.0;
}

class AppSpace {
  static const pageMargin = 20.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Typography: Wix Madefor Display (headlines) + Instrument Sans (body/labels).
class AppText {
  static TextStyle _headline(double size, FontWeight w, double lh, double ls) =>
      GoogleFonts.wixMadeforDisplay(
        fontSize: size,
        fontWeight: w,
        height: lh / size,
        letterSpacing: ls,
        color: AppColors.onSurface,
      );

  static TextStyle _body(double size, FontWeight w, double lh, double ls) =>
      GoogleFonts.instrumentSans(
        fontSize: size,
        fontWeight: w,
        height: lh / size,
        letterSpacing: ls,
        color: AppColors.onSurface,
      );

  static TextStyle get displayLg => _headline(28, FontWeight.w700, 34, -0.4);
  static TextStyle get headlineLg => _headline(24, FontWeight.w700, 30, -0.3);
  static TextStyle get headlineMd => _headline(20, FontWeight.w600, 26, -0.2);
  static TextStyle get titleLg => _headline(18, FontWeight.w600, 24, -0.1);
  static TextStyle get titleMd => _body(16, FontWeight.w600, 22, 0);
  static TextStyle get bodyLg => _body(16, FontWeight.w400, 24, 0);
  static TextStyle get bodyMd => _body(14, FontWeight.w400, 20, 0);
  static TextStyle get bodySm => _body(12, FontWeight.w400, 16, 0.1);
  static TextStyle get labelLg => _body(14, FontWeight.w600, 20, 0.1);
  static TextStyle get labelMd => _body(12, FontWeight.w600, 16, 0.2);
  static TextStyle get labelSm => _body(11, FontWeight.w500, 14, 0.3);
}

String money(num v) => '\$${v.toStringAsFixed(2)}';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    secondaryContainer: AppColors.secondaryContainer,
    surface: AppColors.background,
    onSurface: AppColors.onSurface,
    error: AppColors.error,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.instrumentSansTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.onSurface,
      titleTextStyle: AppText.titleLg,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF34302D),
      contentTextStyle:
          AppText.bodyMd.copyWith(color: const Color(0xFFF8EFEB)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.base),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceLowest,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle:
          AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.base),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.base),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.base),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.base),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.base),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    ),
  );
}
