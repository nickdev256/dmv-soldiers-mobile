import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Light theme built from the DMV Soldiers design system:
/// Oswald for headlines and numbers, Inter for body text and labels.
abstract final class AppTheme {
  static const radius = 8.0; // rounded DEFAULT 0.5rem
  static const radiusLg = 16.0;

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryContainer,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryFixed,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      onTertiary: Colors.white,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      surfaceContainerLowest: AppColors.surfaceContainerLowest,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceContainerHigh,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
    );

    final textTheme = _textTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.secondary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(
            color: AppColors.primaryContainer,
            width: 2,
          ),
        ),
      ),
    );
  }

  static TextTheme _textTheme() {
    TextStyle oswald(
      double size,
      FontWeight weight,
      double height,
      double spacing,
    ) => GoogleFonts.oswald(
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      letterSpacing: size * spacing,
      color: AppColors.onSurface,
    );
    TextStyle inter(
      double size,
      FontWeight weight,
      double height, [
      double spacing = 0,
    ]) => GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      letterSpacing: size * spacing,
      color: AppColors.onSurface,
    );

    return TextTheme(
      // display-hero-mobile / headline-xl-mobile / headline-lg
      displayLarge: oswald(40, FontWeight.w700, 48, 0.02),
      displayMedium: oswald(32, FontWeight.w700, 40, 0.01),
      displaySmall: oswald(48, FontWeight.w700, 52, -0.01), // stat-display
      headlineLarge: oswald(28, FontWeight.w600, 36, 0.01),
      headlineMedium: oswald(22, FontWeight.w600, 30, 0.02),
      headlineSmall: oswald(18, FontWeight.w600, 26, 0.02),
      titleLarge: oswald(22, FontWeight.w600, 30, 0.02),
      bodyLarge: inter(18, FontWeight.w400, 28),
      bodyMedium: inter(16, FontWeight.w400, 24),
      bodySmall: inter(14, FontWeight.w400, 20),
      labelLarge: inter(14, FontWeight.w600, 20, 0.05),
      labelMedium: inter(12, FontWeight.w600, 16, 0.06),
      labelSmall: inter(11, FontWeight.w700, 14, 0.08),
    );
  }
}
