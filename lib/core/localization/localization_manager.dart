import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'language_service.dart';

/// Manages the application's locale state and handles persistence.
class LocalizationManager extends StateNotifier<Locale> {
  final LanguageService _service;

  LocalizationManager(this._service) : super(_service.getLocale());

  /// Future Multi-Language Ready: List of all supported locales
  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('si'), // Sinhala
    Locale('ta'), // Tamil
  ];

  /// Updates the language across the app and saves it locally.
  Future<void> changeLanguage(Locale newLocale) async {
    if (state == newLocale) return; // Prevent unnecessary rebuilds

    // Ensure the locale is supported before applying it
    if (supportedLocales.contains(newLocale)) {
      state = newLocale;
      await _service.setLocale(newLocale);
    }
  }

  /// Helper to check if a specific language is currently active
  bool isLanguage(String languageCode) {
    return state.languageCode == languageCode;
  }
}