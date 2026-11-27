import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Provides the SharedPreferences instance. Overridden in main() and tests.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden with a real instance.',
  );
});

/// Persists and exposes the user's ThemeMode preference.
class ThemeController extends Notifier<ThemeMode> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  ThemeMode build() {
    final stored = _prefs.getString(AppConstants.themePreferenceKey);
    return _fromStorage(stored);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _prefs.setString(AppConstants.themePreferenceKey, _toStorage(mode));
  }

  static ThemeMode _fromStorage(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        // Fresh installs default to warm light (Quiet Paper Studio).
        return ThemeMode.light;
    }
  }

  static String _toStorage(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

/// Preference for the preferred OCR script label (English / Hindi).
class OcrLanguageController extends Notifier<String> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  String build() {
    final stored = _prefs.getString(AppConstants.ocrLanguageKey);
    if (stored != null && AppConstants.ocrLanguages.contains(stored)) {
      return stored;
    }
    // Migrate unsupported legacy values (Chinese/Japanese/Korean, etc.).
    return AppConstants.ocrLanguages.first;
  }

  Future<void> setLanguage(String language) async {
    if (!AppConstants.ocrLanguages.contains(language)) return;
    state = language;
    await _prefs.setString(AppConstants.ocrLanguageKey, language);
  }
}

final ocrLanguageProvider = NotifierProvider<OcrLanguageController, String>(
  OcrLanguageController.new,
);

/// App UI language preference (settings UI only in this phase).
class AppLanguageController extends Notifier<String> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  String build() {
    return _prefs.getString(AppConstants.appLanguageKey) ??
        AppConstants.appLanguages.first;
  }

  Future<void> setLanguage(String language) async {
    if (!AppConstants.appLanguages.contains(language)) return;
    state = language;
    await _prefs.setString(AppConstants.appLanguageKey, language);
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageController, String>(
  AppLanguageController.new,
);
