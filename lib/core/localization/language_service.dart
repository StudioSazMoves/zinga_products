import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enterprise Language Service
/// Handles persistent storage of the user's language preference.
class LanguageService {
  final SharedPreferences _prefs;
  static const String _languageKey = 'app_language_code';

  LanguageService(this._prefs);

  /// Retrieves the saved language. Defaults to English ('en') if none is saved.
  Locale getLocale() {
    final languageCode = _prefs.getString(_languageKey) ?? 'en';
    return Locale(languageCode);
  }

  /// Saves the user's language choice to local storage securely.
  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_languageKey, locale.languageCode);
  }
}