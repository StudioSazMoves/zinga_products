import 'package:flutter/material.dart';

/// Enterprise application constants for ZINGA PRODUCTS ERP.
/// Contains static configurations, breakpoints, and global dimensions.
class AppConstants {
  AppConstants._();

  // App Identity
  static const String appName = 'Zinga Products ERP';
  static const String appVersion = '1.0.0';

  // Responsive Breakpoints (Mobile First Approach)
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 1024.0;
  static const double desktopBreakpoint = 1440.0;

  // Global UI Dimensions
  static const double defaultPadding = 16.0;
  static const double defaultMargin = 16.0;
  static const double defaultRadius = 8.0;
  static const double cardElevation = 2.0;

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // Common Spacing (Vertical & Horizontal)
  static const SizedBox vSpaceSmall = SizedBox(height: 8.0);
  static const SizedBox vSpaceMedium = SizedBox(height: 16.0);
  static const SizedBox vSpaceLarge = SizedBox(height: 32.0);

  static const SizedBox hSpaceSmall = SizedBox(width: 8.0);
  static const SizedBox hSpaceMedium = SizedBox(width: 16.0);
  static const SizedBox hSpaceLarge = SizedBox(width: 32.0);
}