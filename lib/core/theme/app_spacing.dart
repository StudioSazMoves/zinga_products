// lib/core/theme/app_spacing.dart

import 'package:flutter/material.dart';

/// Enterprise Spacing System based on 8pt grid pattern (Apple/Material 3 standard)
class AppSpacing {
  const AppSpacing._();

  // Padding & Margin Dimensions
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // Horizontal Spacers (Gaps)
  static const gapWXs = SizedBox(width: xs);
  static const gapWSm = SizedBox(width: sm);
  static const gapWMd = SizedBox(width: md);
  static const gapWLg = SizedBox(width: lg);
  static const gapWXl = SizedBox(width: xl);

  // Vertical Spacers (Gaps)
  static const gapHXs = SizedBox(height: xs);
  static const gapHSm = SizedBox(height: sm);
  static const gapHMd = SizedBox(height: md);
  static const gapHLg = SizedBox(height: lg);
  static const gapHXl = SizedBox(height: xl);
  static const gapHXxl = SizedBox(height: xxl);
}