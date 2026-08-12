// lib/features/... (ඔයාගේ ලැන්ග්වේජ් මැනේජර් ෆයිල් එක)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 👈 SharedPreferences පාවිච්චි කරන්න මේක අනිවාර්යයි

import 'language_service.dart';
import 'localization_manager.dart';

/// 1. SharedPreferences ලබා දෙන Provider එක (මෙතනම හැදුවම Error එක එන්නේ නෑ)
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

/// Exposes the LanguageService securely
final languageServiceProvider = Provider<LanguageService>((ref) {
  // FutureProvider එකක් නිසා .when හෝ .value පාවිච්චි කළ යුතුය,
  // නැතහොත් පහත පරිදි SharedPreferences ඉන්ස්ටන්ස් එක ලබා ගත හැක:

  // මෙන්න මේ විදිහට Future එක Handle කරගන්න:
  final prefsAsync = ref.watch(sharedPreferencesProvider);

  // දත්ත ලෝඩ් වෙනකම් තාවකාලිකව පාලනය කිරීම සඳහා:
  return prefsAsync.when(
    data: (prefs) => LanguageService(prefs),
    loading: () => throw Exception('SharedPreferences is loading'),
    error: (e, stack) => throw Exception('Failed to load SharedPreferences: $e'),
  );
});

/// The global provider for App Locale.
final localeProvider = StateNotifierProvider<LocalizationManager, Locale>((ref) {
  final service = ref.watch(languageServiceProvider);
  return LocalizationManager(service);
});