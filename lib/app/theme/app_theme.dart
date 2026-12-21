import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// The DMV Soldiers themes: dark for night viewing, light for daytime.
/// Both use the logo's orange and sky blue.
/// Oswald for headlines and numbers, Inter for body text and labels.
abstract final class AppTheme {
  static const radius = 12.0; // buttons, fields
  static const radiusLg = 18.0; // cards

  static ThemeData dark() => build(AppPalette.dark);
  static ThemeData light() => build(AppPalette.light);

  static ThemeData build(AppPalette c) {
    final scheme = ColorScheme(
      brightness: c.brightness,
      primary: c.primaryContainer,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryFixed,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.secondary,
      onSecondary: c.surface,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      tertiary: c.tertiary,
      onTertiary: c.surface,
      error: c.error,
      onError: c.onError,
      errorContainer: c.errorContainer,
      surface: c.surface,
      onSurface: c.onSurface,
      onSurfaceVariant: c.onSurfaceVariant,
      surfaceContainerLowest: c.surfaceContainerLowest,
      surfaceContainerLow: c.surfaceContainerLow,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerHigh: c.surfaceContainerHigh,
      surfaceContainerHighest: c.surfaceContainerHighest,
      outline: c.outline,
      outlineVariant: c.outlineVariant,
      surfaceTint: Colors.transparent,
    );

    final textTheme = _textTheme(c);
    final buttonText = GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.3,
    );
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.surface,
      canvasColor: c.surface,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: c.onSurface),
      dividerTheme: DividerThemeData(
        color: c.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      // Headers stay the same colour when content scrolls under them.
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.headlineSmall,
      ),

      cardTheme: CardThemeData(
        color: c.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: c.outlineVariant),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primaryContainer,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.surfaceContainerHigh,
          disabledForegroundColor: c.outline,
          minimumSize: const Size.fromHeight(54),
          shape: rounded,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primaryContainer,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.surfaceContainerHigh,
          disabledForegroundColor: c.outline,
          elevation: 0,
          minimumSize: const Size(64, 50),
          shape: rounded,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.onSurface,
          side: BorderSide(color: c.outline),
          minimumSize: const Size(64, 50),
          shape: rounded,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerLow,
        hintStyle: textTheme.bodyMedium?.copyWith(color: c.outline),
        labelStyle: textTheme.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        prefixIconColor: c.onSurfaceVariant,
        suffixIconColor: c.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: fieldBorder(c.outlineVariant),
        enabledBorder: fieldBorder(c.outlineVariant),
        focusedBorder: fieldBorder(c.primary, 2),
        errorBorder: fieldBorder(c.error),
        focusedErrorBorder: fieldBorder(c.error, 2),
      ),

      // iPhone-style switches: white knob, orange when on.
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.primaryContainer
              : c.surfaceContainerHighest,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.primaryContainer
              : Colors.transparent,
        ),
        side: BorderSide(color: c.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),

      // Bottom tab bar: brand orange in both themes, white icons and labels.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFFC94D00),
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.white.withValues(alpha: 0.22),
        elevation: 0,
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : Colors.white.withValues(alpha: 0.88),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            letterSpacing: 0.2,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceContainerHighest,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: c.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: c.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.outline,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.onSurfaceVariant,
        textColor: c.onSurface,
      ),
    );
  }

  static TextTheme _textTheme(AppPalette c) {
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
      color: c.onSurface,
    );
    TextStyle inter(
      double size,
      FontWeight weight,
      double height, [
      double spacing = 0,
      Color? color,
    ]) => GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      letterSpacing: size * spacing,
      color: color ?? c.onSurface,
    );

    return TextTheme(
      // Oswald: big, condensed, sporty
      displayLarge: oswald(40, FontWeight.w700, 48, 0.02),
      displayMedium: oswald(32, FontWeight.w700, 40, 0.01),
      displaySmall: oswald(48, FontWeight.w700, 52, -0.01), // scores, stats
      headlineLarge: oswald(28, FontWeight.w600, 36, 0.01),
      headlineMedium: oswald(22, FontWeight.w600, 30, 0.02),
      headlineSmall: oswald(19, FontWeight.w600, 26, 0.02),
      titleLarge: oswald(22, FontWeight.w600, 30, 0.02),
      // Inter: clear and readable
      titleMedium: inter(16, FontWeight.w600, 22),
      titleSmall: inter(14, FontWeight.w600, 20),
      bodyLarge: inter(17, FontWeight.w400, 26),
      bodyMedium: inter(15, FontWeight.w400, 22),
      bodySmall: inter(13, FontWeight.w400, 19, 0, c.onSurfaceVariant),
      labelLarge: inter(14, FontWeight.w600, 20, 0.03),
      labelMedium: inter(12, FontWeight.w600, 16, 0.05),
      labelSmall: inter(11, FontWeight.w700, 14, 0.06),
    );
  }
}
