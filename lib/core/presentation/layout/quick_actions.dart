// lib/core/layout/quick_actions.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Language Switcher
        PopupMenuButton<String>(
          tooltip: 'Change Language',
          offset: const Offset(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          icon: const Icon(CupertinoIcons.globe),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'en', child: Text('English (US)')),
            const PopupMenuItem(value: 'si', child: Text('සිංහල (Sinhala)')),
            const PopupMenuItem(value: 'ta', child: Text('தமிழ் (Tamil)')),
          ],
        ),

        // Theme Switcher
        IconButton(
          icon: Icon(isDarkMode ? CupertinoIcons.sun_max : CupertinoIcons.moon),
          tooltip: 'Toggle Theme',
          onPressed: () {
            // Theme toggle hook (Riverpod/Provider logic here)
          },
        ),
      ],
    );
  }
}