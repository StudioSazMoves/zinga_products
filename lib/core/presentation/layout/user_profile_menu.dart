import 'package:flutter/material.dart';

class UserProfileMenu extends StatelessWidget {
  const UserProfileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tooltip: 'Account Settings',
      child: const CircleAvatar(
        radius: 18,
        backgroundColor: Colors.blueAccent,
        child: Text(
          'AD', // Initials
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
      itemBuilder: (context) => [
        // Profile Header
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Admin User',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                'admin@zinga.com',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),

        // Menu Options
        _buildMenuItem(context, 'profile', Icons.person_outline, 'My Profile'),
        _buildMenuItem(context, 'settings', Icons.settings_outlined, 'Account Settings'),
        const PopupMenuDivider(),
        _buildMenuItem(context, 'logout', Icons.logout_rounded, 'Sign Out', isDestructive: true),
      ],
      onSelected: (value) {
        if (value == 'logout') {
          // TODO: Call Riverpod authProvider.notifier.logout() here
        }
      },
    );
  }

  PopupMenuItem<String> _buildMenuItem(
      BuildContext context,
      String value,
      IconData icon,
      String text,
      {bool isDestructive = false}
      ) {
    final color = isDestructive ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurface;

    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}