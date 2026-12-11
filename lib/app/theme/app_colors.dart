import 'package:flutter/material.dart';

/// Brand colours from the DMV Soldiers design system (Stitch export, DESIGN.md).
abstract final class AppColors {
  // Brand orange
  static const primary = Color(0xFF9F4200);
  static const primaryContainer = Color(0xFFFF6D00); // main button orange
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimaryContainer = Color(0xFF582100);
  static const primaryFixed = Color(0xFFFFDBCB);
  static const primaryFixedDim = Color(0xFFFFB692);

  // Capital blue
  static const secondary = Color(0xFF316383);
  static const secondaryContainer = Color(0xFFAADAFF);
  static const onSecondaryContainer = Color(0xFF2E6080);
  static const tertiary = Color(0xFF296486);
  static const tertiaryContainer = Color(0xFF6AA0C5);

  // Surfaces
  static const surface = Color(0xFFF9F9FF);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF1F3FF);
  static const surfaceContainer = Color(0xFFEBEDF9);
  static const surfaceContainerHigh = Color(0xFFE5E8F4);
  static const surfaceContainerHighest = Color(0xFFDFE2EE);

  // Text
  static const onSurface = Color(0xFF181C24);
  static const onSurfaceVariant = Color(0xFF594136);
  static const outline = Color(0xFF8D7164);
  static const outlineVariant = Color(0xFFE2BFB0);

  // Feedback
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
}
