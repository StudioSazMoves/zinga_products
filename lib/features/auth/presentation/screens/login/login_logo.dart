import 'package:flutter/material.dart';

class LoginLogo extends StatelessWidget {
  final bool isDesktop;

  const LoginLogo({super.key, this.isDesktop = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDesktop ? Colors.white.withValues(alpha:0.1) : colorScheme.primary.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.spa_rounded, // Premium Nature Icon
            size: isDesktop ? 64 : 48,
            color: isDesktop ? Colors.white : colorScheme.primary,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'ZINGA PRODUCTS',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDesktop ? Colors.white : colorScheme.onSurface,
          ),
          textAlign: isDesktop ? TextAlign.left : TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'CNS HEALTHY EXPERT (PVT) LTD',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDesktop ? Colors.white70 : colorScheme.onSurface.withValues(alpha:0.7),
            letterSpacing: 1.2,
          ),
          textAlign: isDesktop ? TextAlign.left : TextAlign.center,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isDesktop ? Colors.white24 : colorScheme.secondary.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "Nature's Goodness In Every Spoon",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              color: isDesktop ? Colors.white : colorScheme.secondary,
            ),
            textAlign: isDesktop ? TextAlign.left : TextAlign.center,
          ),
        ),
      ],
    );
  }
}