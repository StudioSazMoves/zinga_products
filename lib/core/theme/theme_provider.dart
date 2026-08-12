// lib/core/theme/theme_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Theme මාරු කරන State Notifier එක
class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.light; // ඇප් එක ඕපන් වෙද්දී මුලින්ම Light Mode එකෙන් එනවා
  }

  // බොත්තම එබුවම Light නම් Dark වලටත්, Dark නම් Light වලටත් මාරු කරන Function එක
  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }
}

// මුළු ඇප් එකටම Theme එක බෙදන Provider එක
final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});