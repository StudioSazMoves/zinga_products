// lib/core/layout/notification_menu.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NotificationMenu extends StatelessWidget {
  const NotificationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Notifications',
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      icon: Badge(
        label: const Text('3'),
        backgroundColor: Theme.of(context).colorScheme.error,
        child: const Icon(CupertinoIcons.bell),
      ),
      // මෙන්න මෙතන <PopupMenuEntry<String>> කියලා පැහැදිලිව දැම්මා
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            'Notifications',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: '1',
          child: ListTile(
            leading: Icon(CupertinoIcons.doc_checkmark, color: Colors.green),
            title: Text('Report generated'),
            subtitle: Text('Inventory sync completed.', style: TextStyle(fontSize: 11)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        const PopupMenuItem<String>(
          value: '2',
          child: ListTile(
            leading: Icon(CupertinoIcons.exclamationmark_triangle, color: Colors.orange),
            title: Text('Low stock alert'),
            subtitle: Text('5 items are below minimum level.', style: TextStyle(fontSize: 11)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'view_all',
          child: Center(
            child: Text(
              'View All Notifications',
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}