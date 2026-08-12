import 'package:flutter/material.dart';

class SidebarMenu extends StatelessWidget {
  final bool isDrawer;

  const SidebarMenu({super.key, required this.isDrawer});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final menuContent = Container(
      width: 280,
      color: colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Branding Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Icon(Icons.spa_rounded, color: colorScheme.primary, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ZINGA ERP',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 16),

          // Menu Items (Scrollable)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSectionHeader('MAIN', theme),
                _buildMenuItem(Icons.dashboard_rounded, 'Dashboard', true, theme),
                _buildMenuItem(Icons.inventory_2_rounded, 'Inventory', false, theme),
                _buildMenuItem(Icons.shopping_cart_rounded, 'Orders', false, theme),

                const SizedBox(height: 24),
                _buildSectionHeader('MANAGEMENT', theme),
                _buildMenuItem(Icons.people_alt_rounded, 'Customers', false, theme),
                _buildMenuItem(Icons.point_of_sale_rounded, 'POS Billing', false, theme),
                _buildMenuItem(Icons.precision_manufacturing_rounded, 'Manufacturing', false, theme),

                const SizedBox(height: 24),
                _buildSectionHeader('SYSTEM', theme),
                _buildMenuItem(Icons.analytics_rounded, 'Reports', false, theme),
                _buildMenuItem(Icons.settings_rounded, 'Settings', false, theme),
              ],
            ),
          ),
        ],
      ),
    );

    return isDrawer ? Drawer(child: menuContent) : menuContent;
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 8, top: 8),
      child: Text(
        title,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, bool isSelected, ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? colorScheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          size: 22,
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? colorScheme.primary : colorScheme.onSurface,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          // TODO: Implement Navigation using GoRouter
        },
        hoverColor: colorScheme.secondaryContainer.withValues(alpha: 0.3),
      ),
    );
  }
}