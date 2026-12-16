import 'package:flutter/material.dart';

enum AppThemePreference { light, dark, system }

extension AppThemePreferenceX on AppThemePreference {
  String get storageValue => switch (this) {
        AppThemePreference.light => 'light',
        AppThemePreference.dark => 'dark',
        AppThemePreference.system => 'system',
      };

  String get label => switch (this) {
        AppThemePreference.light => 'Terang',
        AppThemePreference.dark => 'Gelap',
        AppThemePreference.system => 'Sistem',
      };

  ThemeMode get themeMode => switch (this) {
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
        AppThemePreference.system => ThemeMode.system,
      };

  static AppThemePreference fromStorage(String? value) => switch (value) {
        'light' => AppThemePreference.light,
        'dark' => AppThemePreference.dark,
        _ => AppThemePreference.system,
      };
}