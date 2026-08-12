// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'core/optimization/performance_optimizer.dart';
import 'core/theme/theme_provider.dart';
import 'core/widgets/app_logo.dart';

import 'features/storefront/presentation/screens/customer_storefront_screen.dart'; // E-commerce Storefront එක

// 🔴 මෙන්න මේක තමයි අපි අලුතින්ම හදපු අපේ සුපිරි Layout එක ලින්ක් කරන තැන
import 'main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PerformanceOptimizer.initializePerformanceHooks();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  runApp(const ProviderScope(child: ZingaErpApp()));
}

class ZingaErpApp extends ConsumerWidget {
  const ZingaErpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final Color primaryGold = const Color(0xFFD4AF37);

    return MaterialApp(
      title: 'ZINGA PRODUCTS',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primaryGold, brightness: Brightness.light),
        useMaterial3: true,
        fontFamilyFallback: const ['Noto Sans Sinhala', 'Noto Sans Tamil'],
      ),

      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primaryGold, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        useMaterial3: true,
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const CustomerStorefrontScreen(), // සාමාන්‍ය වෙබ්සයිට් එක
        '/admin': (context) => const AdminAuthWrapper(), // ඇඩ්මින් ලොගින් එක සහ ERP එක
      },
    );
  }
}

// Admin Auth Wrapper: ඇඩ්මින් ලොග් වෙලාද නැද්ද යන්න පරීක්ෂා කිරීම
class AdminAuthWrapper extends StatelessWidget {
  const AdminAuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryGold = const Color(0xFFD4AF37);

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: const Color(0xFF0A0A0A),
            body: Center(child: CircularProgressIndicator(color: primaryGold)),
          );
        }

        // 🔴 ලොග් වෙලා නම්, අපි අලුතින් හදපු MainLayout එකට යවනවා!
        if (snapshot.hasData) {
          return const MainLayout();
        }
        return const AdminLoginScreen();
      },
    );
  }
}

/// Admin Login Screen - Updated with Official Zinga Logo
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login Failed: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color cardColor = isDark ? const Color(0xFF141414) : Colors.white;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF050505), const Color(0xFF1A1A1A)]
                : [Colors.grey.shade200, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Card(
            elevation: 12,
            color: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
            ),
            margin: const EdgeInsets.all(24),
            child: Container(
              width: 400,
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(height: 70),
                  const SizedBox(height: 24),

                  Text('ZINGA ERP', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 8),
                  Text('Secure Admin Portal', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 14)),
                  const SizedBox(height: 32),

                  TextField(
                    controller: _emailController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    cursorColor: primaryGold,
                    decoration: InputDecoration(
                      labelText: 'Admin Email',
                      labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                      prefixIcon: Icon(Icons.email_outlined, color: isDark ? Colors.white38 : Colors.black38),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: primaryGold, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    cursorColor: primaryGold,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                      prefixIcon: Icon(Icons.lock_outline_rounded, color: isDark ? Colors.white38 : Colors.black38),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: primaryGold, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      onPressed: _isLoading ? null : _login,
                      child: _isLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                          : const Text('Access Dashboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}