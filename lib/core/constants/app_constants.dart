/// App-wide constants for SnapText (Phase 0–1).
abstract final class AppConstants {
  static const String appName = 'SnapText';
  static const String tagline = 'Scan. Extract. Edit. Done.';
  static const String greeting = 'Your text, ready in seconds.';
  static const String version = '1.0.0';

  static const String themePreferenceKey = 'theme_mode';
  static const String appLanguageKey = 'app_language';
  static const String ocrLanguageKey = 'ocr_language';

  /// OCR languages exposed in UI only — engines arrive in a later phase.
  static const List<String> ocrLanguages = [
    'English',
    'Hindi',
    'Chinese',
    'Japanese',
    'Korean',
  ];

  static const List<String> appLanguages = ['System', 'English', 'Hindi'];
}

/// Spacing design tokens.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Border radius design tokens.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;
}

/// Elevation design tokens.
abstract final class AppElevation {
  static const double none = 0;
  static const double low = 1;
  static const double medium = 3;
  static const double high = 6;
}

/// Minimum practical tap target size (accessibility).
abstract final class AppTapTargets {
  static const double min = 48;
}
