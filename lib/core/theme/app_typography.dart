// lib/core/theme/app_typography.dart

import 'package:flutter/material.dart';

/// Enterprise Typography System
/// Tip: Combine with 'Inter' or 'SF Pro' font family in pubspec.yaml for best results.
class AppTypography {
  const AppTypography._();

  // 1. Displays (For hero sections and giant metrics)
  static const TextStyle displayLarge = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.5, // Tight spacing for large Apple-like text
    height: 1.1,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  // 2. Dashboard Numbers (Specifically for ERP Analytics)
  static const TextStyle dashboardNumber = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()], // Keeps numbers aligned in tables
  );

  // 3. Headlines & Titles (For Page headers and Dialogs)
  static const TextStyle headline = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    height: 1.3,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.4,
  );

  // 4. Body & Tables (For everyday ERP data)
  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.5,
  );

  static const TextStyle tableHeader = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.2,
  );

  // 5. Buttons & Actions
  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.25,
    height: 1.2,
  );

  // 6. Captions & Small Text
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.4,
  );
}