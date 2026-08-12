// lib/core/layout/enterprise_scaffold.dart

import 'package:flutter/material.dart';
import 'responsive_layout.dart';

/// The root scaffold for the Enterprise ERP application.
class EnterpriseScaffold extends StatelessWidget {
  final Widget body;
  final Widget sidebar;
  final PreferredSizeWidget? mobileAppBar;

  const EnterpriseScaffold({
    super.key,
    required this.body,
    required this.sidebar,
    this.mobileAppBar,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      // Desktop: Fixed Sidebar on the left, Content on the right
      desktop: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 280, // Standard enterprise sidebar width
              child: sidebar,
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(
              child: body,
            ),
          ],
        ),
      ),
      // Tablet/Mobile: Drawer for Sidebar, Content takes full width
      tablet: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: mobileAppBar,
        drawer: Drawer(child: sidebar),
        body: body,
      ),
      mobile: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: mobileAppBar,
        drawer: Drawer(child: sidebar),
        body: body,
      ),
    );
  }
}