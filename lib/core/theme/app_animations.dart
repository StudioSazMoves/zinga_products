// lib/core/theme/app_animations.dart

import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'app_typography.dart';

/// Enterprise Animation Specs (Fluent/Apple Motion Guidelines)
class AppAnimations {
  const AppAnimations._();

  // Durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);

  // Curves
  static const Curve smoothIn = Curves.easeOutCubic;
  static const Curve bouncy = Curves.elasticOut;
}

/// 1. Hover Scale Animation (Ideal for ERP Cards & Buttons)
class AppHoverAnimation extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const AppHoverAnimation({super.key, required this.child, this.onTap});

  @override
  State<AppHoverAnimation> createState() => _AppHoverAnimationState();
}

class _AppHoverAnimationState extends State<AppHoverAnimation> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.02 : 1.0,
          duration: AppAnimations.fast,
          curve: AppAnimations.smoothIn,
          child: widget.child,
        ),
      ),
    );
  }
}

/// 2. Fade In Animation (For loading new data in Dashboard)
class AppFadeAnimation extends StatelessWidget {
  final Widget child;
  const AppFadeAnimation({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: AppAnimations.normal,
      curve: AppAnimations.smoothIn,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value,
          child: childWidget,
        );
      },
      child: child,
    );
  }
}

/// 3. Slide In Animation (For list items and cards)
class AppSlideAnimation extends StatelessWidget {
  final Widget child;
  final Offset startOffset;

  const AppSlideAnimation({
    super.key,
    required this.child,
    this.startOffset = const Offset(0.0, 0.1),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(begin: startOffset, end: Offset.zero),
      duration: AppAnimations.normal,
      curve: AppAnimations.smoothIn,
      builder: (context, value, childWidget) {
        return FractionalTranslation(
          translation: value,
          child: childWidget,
        );
      },
      child: AppFadeAnimation(child: child), // Combines Slide + Fade
    );
  }
}

/// 4. Global Loading Animation Widget
class AppLoadingAnimation extends StatelessWidget {
  final String? message;
  const AppLoadingAnimation({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 3.0),
          if (message != null) ...[
            AppSpacing.gapHMd,
            Text(message!, style: AppTypography.caption),
          ]
        ],
      ),
    );
  }
}