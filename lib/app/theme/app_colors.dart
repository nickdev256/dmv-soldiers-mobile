import 'package:flutter/material.dart';

/// One full set of DMV Soldiers colours, taken from the team logo
/// (bright orange basketball, sky-blue helmet). The app has two:
/// [AppPalette.dark] for night viewing and [AppPalette.light] for daytime.
///
/// The names follow Material 3 roles.
@immutable
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.primaryFixed,
    required this.primaryFixedDim,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.success,
    required this.shimmerShine,
  });

  final Brightness brightness;

  /// Orange for accents: icons, links, highlights.
  final Color primary;

  /// Orange for filled buttons (white text sits on it).
  final Color primaryContainer;
  final Color onPrimary;
  final Color onPrimaryContainer;

  /// Soft orange tint for badges and icon backgrounds.
  final Color primaryFixed;
  final Color primaryFixedDim;

  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color tertiaryContainer;

  /// Page background.
  final Color surface;

  /// Cards.
  final Color surfaceContainerLowest;

  /// Fields and rows.
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;

  /// Main text.
  final Color onSurface;

  /// Secondary text.
  final Color onSurfaceVariant;

  /// Hints and strong borders.
  final Color outline;

  /// Card borders and dividers.
  final Color outlineVariant;

  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color success;

  /// The moving highlight on loading placeholders.
  final Color shimmerShine;

  /// Night "game-day" look: near-black navy, white text.
  static const dark = AppPalette(
    brightness: Brightness.dark,
    primary: Color(0xFFFF7A1F),
    primaryContainer: Color(0xFFF26300),
    onPrimary: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFFFFDBCB),
    primaryFixed: Color(0xFF3A2312),
    primaryFixedDim: Color(0xFFFFB692),
    secondary: Color(0xFF8CBDE3),
    secondaryContainer: Color(0xFF1C3850),
    onSecondaryContainer: Color(0xFFCBE6FF),
    tertiary: Color(0xFF6A9EC5),
    tertiaryContainer: Color(0xFF6AA0C5),
    surface: Color(0xFF0A0E15),
    surfaceContainerLowest: Color(0xFF121822),
    surfaceContainerLow: Color(0xFF161D28),
    surfaceContainer: Color(0xFF1B2330),
    surfaceContainerHigh: Color(0xFF222B39),
    surfaceContainerHighest: Color(0xFF2B3546),
    onSurface: Color(0xFFF4F6FA),
    onSurfaceVariant: Color(0xFFA7B1C2),
    outline: Color(0xFF5E6A80),
    outlineVariant: Color(0xFF263041),
    error: Color(0xFFFF6B6B),
    onError: Color(0xFF1A0000),
    errorContainer: Color(0xFF3B1518),
    success: Color(0xFF3DD68C),
    shimmerShine: Color(0xFF3A4659),
  );

  /// Daytime look: white cards on a soft grey page, dark text.
  /// Text colours meet the 4.5:1 contrast guideline on white.
  static const light = AppPalette(
    brightness: Brightness.light,
    primary: Color(0xFFC2410C),
    primaryContainer: Color(0xFFE25B00),
    onPrimary: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFF4A1A00),
    primaryFixed: Color(0xFFFFE8D9),
    primaryFixedDim: Color(0xFFFFB692),
    secondary: Color(0xFF2D6A99),
    secondaryContainer: Color(0xFFD6E9F8),
    onSecondaryContainer: Color(0xFF0D3350),
    tertiary: Color(0xFF3F7AA6),
    tertiaryContainer: Color(0xFF6AA0C5),
    surface: Color(0xFFF3F5F8),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEEF1F5),
    surfaceContainer: Color(0xFFE8ECF1),
    surfaceContainerHigh: Color(0xFFE1E6EC),
    surfaceContainerHighest: Color(0xFFD8DEE6),
    onSurface: Color(0xFF0F1722),
    onSurfaceVariant: Color(0xFF55606F),
    outline: Color(0xFF6B7585),
    outlineVariant: Color(0xFFDDE2E8),
    error: Color(0xFFC62828),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFDE7E7),
    success: Color(0xFF1B7F4B),
    shimmerShine: Color(0xFFF7F9FB),
  );
}

/// The colours of the theme currently on screen.
///
/// Screens read colours from here (e.g. `AppColors.surface`). When the
/// fan switches between light and dark, the app calls [use] and redraws
/// every screen, so these always match the active theme.
abstract final class AppColors {
  static AppPalette _current = AppPalette.dark;

  static AppPalette get current => _current;

  /// Switches the active palette. Returns true if it changed.
  static bool use(AppPalette palette) {
    if (identical(palette, _current)) return false;
    _current = palette;
    return true;
  }

  static bool get isDark => _current.brightness == Brightness.dark;

  static Color get primary => _current.primary;
  static Color get primaryContainer => _current.primaryContainer;
  static Color get onPrimary => _current.onPrimary;
  static Color get onPrimaryContainer => _current.onPrimaryContainer;
  static Color get primaryFixed => _current.primaryFixed;
  static Color get primaryFixedDim => _current.primaryFixedDim;
  static Color get secondary => _current.secondary;
  static Color get secondaryContainer => _current.secondaryContainer;
  static Color get onSecondaryContainer => _current.onSecondaryContainer;
  static Color get tertiary => _current.tertiary;
  static Color get tertiaryContainer => _current.tertiaryContainer;
  static Color get surface => _current.surface;
  static Color get surfaceContainerLowest => _current.surfaceContainerLowest;
  static Color get surfaceContainerLow => _current.surfaceContainerLow;
  static Color get surfaceContainer => _current.surfaceContainer;
  static Color get surfaceContainerHigh => _current.surfaceContainerHigh;
  static Color get surfaceContainerHighest => _current.surfaceContainerHighest;
  static Color get onSurface => _current.onSurface;
  static Color get onSurfaceVariant => _current.onSurfaceVariant;
  static Color get outline => _current.outline;
  static Color get outlineVariant => _current.outlineVariant;
  static Color get error => _current.error;
  static Color get onError => _current.onError;
  static Color get errorContainer => _current.errorContainer;
  static Color get success => _current.success;
  static Color get shimmerShine => _current.shimmerShine;
}
