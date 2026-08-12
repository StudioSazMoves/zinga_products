import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enterprise Theme Repository
/// Handles persistent storage of the user's theme preference.
class ThemeRepository {
  final SharedPreferences _prefs;
  static const String _themeKey = 'app_theme_mode';

  ThemeRepository(this._prefs);

  /// Retrieves the saved theme mode. Defaults to System if none is saved.
  ThemeMode getThemeMode() {
    final themeString = _prefs.getString(_themeKey);

    return ThemeMode.values.firstWhere(
          (element) => element.name == themeString,
      orElse: () => ThemeMode.system, // Default fallback
    );
  }

  /// Saves the user's theme choice to local storage securely.
  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
  }
}