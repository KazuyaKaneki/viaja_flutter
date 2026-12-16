import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/theme/theme_preference.dart';

class ThemePreferenceRepository {
  static const String storageKey = 'viaja_theme_preference';

  Future<AppThemePreference> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppThemePreferenceX.fromStorage(prefs.getString(storageKey));
  }

  Future<void> save(AppThemePreference preference) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, preference.storageValue);
  }
}