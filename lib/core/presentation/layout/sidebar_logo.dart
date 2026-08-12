// lib/core/layout/sidebar_logo.dart

import 'package:flutter/material.dart';

class SidebarLogo extends StatelessWidget {
  final bool isCollapsed;
  final VoidCallback onToggle;

  const SidebarLogo({
    super.key,
    required this.isCollapsed,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 16.0),
      child: Row(
        mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
        children: [
          if (!isCollapsed)
            Expanded(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 32,
                      width: 32,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'ZINGA ERP',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          IconButton(
            icon: Icon(isCollapsed ? Icons.menu : Icons.menu_open),
            onPressed: onToggle,
            tooltip: isCollapsed ? 'Expand Menu' : 'Collapse Menu',
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}