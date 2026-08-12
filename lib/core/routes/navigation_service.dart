import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Centralized Navigation Service.
/// Allows navigation from outside the widget tree (e.g., Providers, UseCases)
/// maintaining Clean Architecture principles.
class NavigationService {
  NavigationService._();

  static final NavigationService instance = NavigationService._();

  // Global key to access the navigator state anywhere
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Helper to get the current context safely
  BuildContext? get context => navigatorKey.currentContext;

  /// Replace the current route (No back button)
  void go(String routeName, {Object? extra}) {
    if (context != null) {
      context!.go(routeName, extra: extra);
    }
  }

  /// Push a new route on top of the stack
  void push(String routeName, {Object? extra}) {
    if (context != null) {
      context!.push(routeName, extra: extra);
    }
  }

  /// Replace the top-most route
  void pushReplacement(String routeName, {Object? extra}) {
    if (context != null) {
      context!.pushReplacement(routeName, extra: extra);
    }
  }

  /// Go back to the previous route
  void pop<T extends Object?>([T? result]) {
    if (context != null && context!.canPop()) {
      context!.pop(result);
    }
  }
}