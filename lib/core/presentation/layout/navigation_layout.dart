import 'package:flutter/material.dart';
import 'sidebar_menu.dart';
import 'top_app_bar.dart';

/// Core Responsive Layout Engine.
/// Adapts seamlessly between Desktop, Tablet, and Mobile.
class NavigationLayout extends StatelessWidget {
  final Widget child;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  NavigationLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1024;


    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      // Drawer is only used on Mobile and Tablet
      drawer: !isDesktop ? const SidebarMenu(isDrawer: true) : null,
      body: Row(
        children: [
          // Persistent Sidebar for Desktop
          if (isDesktop) const SidebarMenu(isDrawer: false),

          // Main Content Area
          Expanded(
            child: Column(
              children: [
                // Stripe/Shopify inspired Top Bar
                EnterpriseTopAppBar(
                  onMenuPressed: () {
                    if (!isDesktop) {
                      _scaffoldKey.currentState?.openDrawer();
                    }
                  },
                  isDesktop: isDesktop,
                ),

                // Actual Screen Content
                Expanded(
                  child: ClipRRect(
                    // SAP inspired clean content area separation
                    borderRadius: isDesktop
                        ? const BorderRadius.only(topLeft: Radius.circular(24))
                        : BorderRadius.zero,
                    child: Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}