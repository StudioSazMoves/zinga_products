import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'navigation_service.dart';
import 'route_names.dart';

/// Enterprise GoRouter Configuration.
/// Handles route mapping, initial routing, and global error handling.
class AppPages {
  AppPages._();

  static final GoRouter router = GoRouter(
    navigatorKey: NavigationService.instance.navigatorKey,
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true, // Set to false in production

    // Default error screen for unknown routes
    errorBuilder: (context, state) => const SizedBox.shrink(), // TODO: Add ErrorScreen later

    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add SplashScreen
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add LoginScreen
      ),
      GoRoute(
        path: RouteNames.dashboard,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add DashboardScreen
      ),
      GoRoute(
        path: RouteNames.inventory,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add InventoryScreen
      ),
      GoRoute(
        path: RouteNames.manufacturing,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add ManufacturingScreen
      ),
      GoRoute(
        path: RouteNames.products,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add ProductsScreen
      ),
      GoRoute(
        path: RouteNames.categories,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add CategoriesScreen
      ),
      GoRoute(
        path: RouteNames.customers,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add CustomersScreen
      ),
      GoRoute(
        path: RouteNames.suppliers,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add SuppliersScreen
      ),
      GoRoute(
        path: RouteNames.employees,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add EmployeesScreen
      ),
      GoRoute(
        path: RouteNames.orders,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add OrdersScreen
      ),
      GoRoute(
        path: RouteNames.payments,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add PaymentsScreen
      ),
      GoRoute(
        path: RouteNames.finance,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add FinanceScreen
      ),
      GoRoute(
        path: RouteNames.reports,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add ReportsScreen
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add SettingsScreen
      ),
      GoRoute(
        path: RouteNames.support,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add SupportScreen
      ),
      GoRoute(
        path: RouteNames.ai,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add AIScreen
      ),
      GoRoute(
        path: RouteNames.website,
        builder: (context, state) => const SizedBox.shrink(), // TODO: Add WebsiteScreen
      ),
    ],
  );
}