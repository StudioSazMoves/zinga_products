// lib/core/layout/enterprise_sidebar.dart

import 'package:flutter/material.dart';
import 'sidebar_logo.dart';
import 'sidebar_footer.dart';

/// The Master Sidebar Component combining Logo, Search, Groups, and Footer.
class EnterpriseSidebar extends StatefulWidget {
  final bool initiallyCollapsed;
  final List<Widget> menuGroups;

  const EnterpriseSidebar({
    super.key,
    this.initiallyCollapsed = false,
    required this.menuGroups,
  });

  @override
  State<EnterpriseSidebar> createState() => _EnterpriseSidebarState();
}

class _EnterpriseSidebarState extends State<EnterpriseSidebar> {
  late bool _isCollapsed;

  @override
  void initState() {
    super.initState();
    _isCollapsed = widget.initiallyCollapsed;
  }

  void _toggleSidebar() {
    setState(() {
      _isCollapsed = !_isCollapsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: _isCollapsed ? 72.0 : 280.0,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant, width: 1.0),
        ),
      ),
      child: Column(
        children: [
          // 1. Logo & Toggle Button
          SidebarLogo(
            isCollapsed: _isCollapsed,
            onToggle: _toggleSidebar,
          ),

          // 2. Search Menu (Visible only when expanded)
          if (!_isCollapsed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SizedBox(
                height: 36,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search menus...',
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.0),
                      borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.0),
                      borderSide: BorderSide(color: theme.colorScheme.primary),
                    ),
                  ),
                ),
              ),
            ),

          // 3. Scrollable Navigation Items / Groups
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: ListView(
                padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                children: widget.menuGroups,
              ),
            ),
          ),

          // 4. User Footer
          SidebarFooter(
            isCollapsed: _isCollapsed,
            userName: 'System Admin',
            userRole: 'Administrator',
            onSettingsTap: () {
              // Open Settings Hook
            },
          ),
        ],
      ),
    );
  }
}