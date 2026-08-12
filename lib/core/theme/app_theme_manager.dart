import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'theme_repository.dart';

class AppThemeManager extends StateNotifier<ThemeMode> {
  final ThemeRepository _repository;

  AppThemeManager(this._repository) : super(_repository.getThemeMode());

  Future<void> changeTheme(ThemeMode mode) async {
    if (state == mode) return;

    state = mode;
    await _repository.setThemeMode(mode);
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await changeTheme(newMode);
  }
}