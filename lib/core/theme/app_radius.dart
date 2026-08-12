import 'package:flutter/material.dart';

/// Border radius configurations for a modern, smooth UI.
class AppRadius {
  AppRadius._();

  // Raw Values
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double circular = 100.0; // For avatars and pills

  // BorderRadii Objects
  static final BorderRadius radiusXs = BorderRadius.circular(xs);
  static final BorderRadius radiusSm = BorderRadius.circular(sm);
  static final BorderRadius radiusMd = BorderRadius.circular(md);
  static final BorderRadius radiusLg = BorderRadius.circular(lg);
  static final BorderRadius radiusXl = BorderRadius.circular(xl);

  // Custom Shapes for Material 3
  static final RoundedRectangleBorder shapeSm = RoundedRectangleBorder(borderRadius: radiusSm);
  static final RoundedRectangleBorder shapeMd = RoundedRectangleBorder(borderRadius: radiusMd);
  static final RoundedRectangleBorder shapeLg = RoundedRectangleBorder(borderRadius: radiusLg);
}