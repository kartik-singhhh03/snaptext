/// App-wide constants for SnapText.
abstract final class AppConstants {
  static const String appName = 'SnapText';
  static const String tagline = 'Scan. Extract. Edit. Export.';
  static const String editorialAccent = 'ready to edit.';
  static const String greeting = 'Scan printed pages. Extract text offline.';
  static const String version = '1.0.0';

  /// Public HTTPS privacy policy URL — leave empty until hosted.
  /// Example once live: `https://YOUR_DOMAIN/privacy`
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
  );

  /// Public HTTPS terms of use URL — leave empty until hosted.
  /// Example once live: `https://YOUR_DOMAIN/terms`
  static const String termsOfUseUrl = String.fromEnvironment('TERMS_OF_USE_URL');

  /// Public support email — leave empty until confirmed.
  static const String supportEmail = String.fromEnvironment('SUPPORT_EMAIL');

  /// Published Google Play listing URL — leave empty until published.
  static const String playStoreUrl = String.fromEnvironment('PLAY_STORE_URL');

  static const String themePreferenceKey = 'theme_mode';
  static const String appLanguageKey = 'app_language';
  static const String ocrLanguageKey = 'ocr_language';

  /// OCR mode labels wired to [OcrScript] (Auto / Latin / Devanagari).
  static const List<String> ocrLanguages = ['Auto', 'English', 'Hindi'];

  /// UI language preference (display only until localization is wired).
  static const List<String> appLanguages = ['System', 'English'];
}

/// Spacing design tokens (4pt base).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md12 = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Border radius design tokens — restrained, editorial.
abstract final class AppRadii {
  static const double xs = 6;
  static const double sm = 8;
  static const double md12 = 12;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 16;
  static const double full = 999;
}

/// Elevation design tokens — prefer borders over shadow.
abstract final class AppElevation {
  static const double none = 0;
  static const double low = 0.5;
  static const double medium = 2;
  static const double high = 4;
}

/// Minimum practical tap target size (accessibility).
abstract final class AppTapTargets {
  static const double min = 48;
}

/// Motion durations for purposeful transitions.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 180);
  static const Duration sheet = Duration(milliseconds: 220);
}