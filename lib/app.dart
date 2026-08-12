import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/routes/app_pages.dart'; // <--- AppRouter වෙනුවට AppPages import කරලා තියෙන්නේ
import 'core/theme/app_theme.dart';

/// Root Material Application Widget.
/// Configures theme, routing, and responsive application bounds.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Theme Configuration
      themeMode: ThemeMode.system, // Auto-switches based on OS preference
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // GoRouter Configuration (මේකෙන් තමයි errors දෙක හැදෙන්නේ)
      routerConfig: AppPages.router,

      // Responsive Builder Wrapper
      builder: (context, child) {
        // Enforce global text scaling constraints for enterprise consistency
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}