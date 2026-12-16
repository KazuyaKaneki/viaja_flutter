import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/theme/theme_preference.dart';
import 'package:viaja_app/core/theme/theme_preference_repository.dart';

final themePreferenceRepositoryProvider = Provider<ThemePreferenceRepository>((ref) {
  return ThemePreferenceRepository();
});

final themePreferenceProvider =
    AsyncNotifierProvider<ThemePreferenceController, AppThemePreference>(
  ThemePreferenceController.new,
);

class ThemePreferenceController extends AsyncNotifier<AppThemePreference> {
  @override
  Future<AppThemePreference> build() async {
    return ref.read(themePreferenceRepositoryProvider).load();
  }

  Future<void> setPreference(AppThemePreference preference) async {
    state = AsyncData(preference);
    await ref.read(themePreferenceRepositoryProvider).save(preference);
  }
}