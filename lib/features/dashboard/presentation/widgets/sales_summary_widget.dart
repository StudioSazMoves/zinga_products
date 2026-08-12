import 'package:flutter/material.dart';
import '../providers/dashboard_constants.dart';

class SalesSummaryWidget extends StatelessWidget {
  const SalesSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(DashboardConstants.cardBorderRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sales Summary',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildSummaryBox(context, 'Today', 'Rs. 45,200', '+12%', Colors.green),
              _buildSummaryBox(context, 'This Week', 'Rs. 312,000', '+5%', Colors.green),
              _buildSummaryBox(context, 'This Month', 'Rs. 1,450,000', '-2%', theme.colorScheme.error),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox(BuildContext context, String title, String amount, String trend, Color trendColor) {
    final theme = Theme.of(context);

    return Container(
      width: 150, // Fixed width for nice wrapping
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                trend.startsWith('+') ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                size: 14,
                color: trendColor,
              ),
              const SizedBox(width: 4),
              Text(
                trend,
                style: theme.textTheme.labelSmall?.copyWith(color: trendColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}