// lib/core/layout/enterprise_appbar.dart

import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'quick_actions.dart';
import 'notification_menu.dart';
import 'profile_menu.dart';

/// The Master Enterprise Top App Bar.
class EnterpriseAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showMobileLogo;

  const EnterpriseAppBar({
    super.key,
    this.showMobileLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 1100;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              // Mobile Hamburger Menu (Handled automatically by Scaffold if drawer is present,
              // but we leave space if not desktop)
              if (!isDesktop) const SizedBox(width: 40), // Placeholder for Scaffold Drawer Icon

              // Company Logo (Shows only on Mobile/Tablet since Desktop has it in the Sidebar)
              if (!isDesktop && showMobileLogo) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6.0),
                  child: Image.asset(
                    'assets/images/logo.png', // Or logo.jpg based on your current asset
                    height: 28,
                    width: 28,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
              ],

              // Expanded Space on Desktop to push Search Bar to center/left
              if (isDesktop) const SizedBox(width: 24),

              // Global Search Bar
              const GlobalSearchBar(),

              const Spacer(),

              // Quick Actions (Language & Theme)
              const QuickActions(),

              const SizedBox(width: 4),

              // Notifications
              const NotificationMenu(),

              const SizedBox(width: 12),

              // Vertical Divider
              Container(
                height: 32,
                width: 1,
                color: theme.colorScheme.outlineVariant,
              ),

              const SizedBox(width: 12),

              // User Profile
              const ProfileMenu(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64.0);
}