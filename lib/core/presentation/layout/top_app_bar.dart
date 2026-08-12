import 'package:flutter/material.dart';
import 'user_profile_menu.dart';

class EnterpriseTopAppBar extends StatelessWidget {
  final VoidCallback onMenuPressed;
  final bool isDesktop;

  const EnterpriseTopAppBar({
    super.key,
    required this.onMenuPressed,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: colorScheme.surface,
      child: Row(
        children: [
          // Hamburger Menu (Mobile/Tablet only)
          if (!isDesktop)
            IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: onMenuPressed,
              tooltip: 'Open Menu',
            ),

          if (!isDesktop) const SizedBox(width: 8),

          // Search Bar (Microsoft Admin Center Style)
          Expanded(
            child: Align(
              alignment: isDesktop ? Alignment.centerLeft : Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search anywhere...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
              ),
            ),
          ),

          // Action Icons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIconButton(Icons.language_rounded, 'Language', context),
              const SizedBox(width: 8),
              _buildIconButton(Icons.dark_mode_outlined, 'Theme', context),
              const SizedBox(width: 8),
              _buildNotificationIcon(context),
              const SizedBox(width: 16),

              // User Profile Dropdown
              const UserProfileMenu(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, String tooltip, BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 22, color: Theme.of(context).colorScheme.onSurfaceVariant),
      tooltip: tooltip,
      onPressed: () {}, // TODO: Implement logic
      splashRadius: 24,
    );
  }

  Widget _buildNotificationIcon(BuildContext context) {
    return Stack(
      children: [
        _buildIconButton(Icons.notifications_outlined, 'Notifications', context),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}