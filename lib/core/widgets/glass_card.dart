// lib/core/widgets/glass_card.dart

import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;

  const GlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    // දැනට තියෙන්නේ Dark Mode ද Light Mode ද කියලා අඳුරගන්න
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15), // බ්ලර් (Blur) කරන ප්‍රමාණය
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            // Light Mode එකේදී සුදු පාට අර්ධ විනිවිද පෙනෙනවා, Dark Mode එකේදී Neon Teal පාටක් එනවා
            color: isDark
                ? Colors.tealAccent.withOpacity(0.05)
                : Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark
                  ? Colors.tealAccent.withOpacity(0.3) // Dark Mode Neon Border
                  : Colors.white.withOpacity(0.8),     // Light Mode Clean Border
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}