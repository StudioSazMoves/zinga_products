import 'package:flutter/material.dart';

/// Premium soft shadows for floating elements, cards, and dropdowns.
/// Gives depth without looking harsh or outdated.
class AppShadows {
  AppShadows._();

  // Light Theme Shadows
  static final List<BoxShadow> lightCardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.04),
      blurRadius: 10,
      spreadRadius: 0,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> lightFloatingShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.08),
      blurRadius: 20,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
  ];

  // Dark Theme Shadows (Subtler, mostly using glow or very tight shadows)
  static final List<BoxShadow> darkCardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.3),
      blurRadius: 8,
      spreadRadius: 0,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> darkFloatingShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.5),
      blurRadius: 16,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
  ];
}