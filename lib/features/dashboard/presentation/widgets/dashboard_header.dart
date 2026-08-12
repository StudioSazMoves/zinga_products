import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/dashboard_constants.dart';

/// Responsive Dashboard Header (Material 3)
class DashboardHeader extends StatelessWidget {
  final String userName;
  final VoidCallback? onPrimaryAction;

  const DashboardHeader({
    super.key,
    required this.userName,
    this.onPrimaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    // Format current date: e.g., "Monday, 12 August 2026"
    final currentDate = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentDate,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome back, $userName',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DashboardConstants.subtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!isMobile && onPrimaryAction != null)
          FilledButton.icon(
            onPressed: onPrimaryAction,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Transaction'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
      ],
    );
  }
}