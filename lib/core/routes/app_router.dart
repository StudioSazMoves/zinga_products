import 'package:flutter/material.dart';

/// Centralized Native Routing Architecture.
/// Handles route generation and navigation logic without external dependencies.
class AppRouter {
  AppRouter._();

  // Route Names
  static const String initial = '/';
  static const String dashboard = '/dashboard';

  /// Global Route Generator
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initial:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('ZINGA PRODUCTS - Initializing...'),
            ),
          ),
        );

    // Add future module routes here (e.g., Auth, Dashboard, Inventory)

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('Route not defined: ${settings.name}'),
            ),
          ),
        );
    }
  }
}