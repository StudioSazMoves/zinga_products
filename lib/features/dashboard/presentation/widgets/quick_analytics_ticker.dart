// lib/features/dashboard/presentation/widgets/quick_analytics_ticker.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'analytics_controller.dart';

class QuickAnalyticsTicker extends ConsumerWidget {
  const QuickAnalyticsTicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ඩේටා ටික ගන්නවා
    final stats = ref.watch(quickAnalyticsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: 38, // සිහින් පටියක් (Sleek Tape)
      decoration: BoxDecoration(
        // Light Mode එකේදී තද කොළ පාට, Dark Mode එකේදී තද කළු පාට (Premium look)
        color: isDark ? const Color(0xFF050505) : Colors.teal.shade900,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.tealAccent.withOpacity(0.2) : Colors.teal.shade700,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // තිරයට වඩා දත්ත දිග නම් හරහට ස්ක්‍රෝල් (Scroll) කරන්න පුළුවන්
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: 16),
            _buildTickerItem(
                icon: Icons.trending_up_rounded,
                text: 'Today\'s Revenue: ${stats['revenue']}',
                iconColor: Colors.greenAccent
            ),
            _buildDivider(),
            _buildTickerItem(
                icon: Icons.shopping_cart_checkout_rounded,
                text: 'New Orders: ${stats['orders']}',
                iconColor: Colors.blueAccent
            ),
            _buildDivider(),
            _buildTickerItem(
                icon: Icons.warning_amber_rounded,
                text: 'Low Stock Items: ${stats['lowStock']}',
                iconColor: Colors.orangeAccent
            ),
            _buildDivider(),
            _buildTickerItem(
                icon: Icons.sync_rounded,
                text: 'System Sync: Online & Secured',
                iconColor: Colors.tealAccent
            ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }

  // ටිකර් එක ඇතුළේ තියෙන එක අයිටම් එකක් හදන ෆන්ක්ෂන් එක
  Widget _buildTickerItem({required IconData icon, required String text, required Color iconColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // අයිටම් අතර තියෙන සිරස් ඉර (Vertical Divider)
  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 18,
      color: Colors.white30,
    );
  }
}