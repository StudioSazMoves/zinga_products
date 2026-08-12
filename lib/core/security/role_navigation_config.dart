import 'module_permissions.dart';

/// Defines navigation visibility based on modules.
/// Ensures users only see menu items they have access to.
class RoleNavigationConfig {
  RoleNavigationConfig._();

  /// Maps route paths to their required modules.
  /// Used by GoRouter redirect guards or Sidebar Menu Builder.
  static const Map<String, AppModule> routeModuleMap = {
    '/dashboard': AppModule.dashboard,
    '/inventory': AppModule.inventory,
    '/products': AppModule.products,
    '/pos': AppModule.posBilling,
    '/finance': AppModule.finance,
    '/settings': AppModule.settings,
    '/ai-insights': AppModule.aiManagement,
    '/marketing': AppModule.marketing,
  };

  /// List of public routes accessible to everyone (no auth needed)
  static const List<String> publicRoutes = [
    '/login',
    '/forgot-password',
    '/terms',
  ];

  /// List of universal authenticated routes (all logged-in users)
  static const List<String> universalAuthRoutes = [
    '/profile',
    '/settings/password',
  ];
}