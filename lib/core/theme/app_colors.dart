import 'package:material_ui/material_ui.dart';

/// Phase 5E editorial colour tokens (Photsy-inspired, SnapText-original).
abstract final class AppColors {
  // Accents
  static const Color accent = Color(0xFF315FA8);
  static const Color accentSoft = Color(0xFF91B8EB);
  static const Color accentMuted = Color(0xFFE8EEF7);
  static const Color coral = Color(0xFFE98273);
  static const Color lavender = Color(0xFFB7A8D9);

  // Light
  static const Color lightBackground = Color(0xFFF7F6F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF0EEE8);
  static const Color lightBorder = Color(0xFFE7E4DE);

  // Dark
  static const Color darkBackground = Color(0xFF111922);
  static const Color darkSurface = Color(0xFF1B2734);
  static const Color darkSurfaceAlt = Color(0xFF243343);
  static const Color darkBorder = Color(0xFF354253);

  // Text
  static const Color textPrimaryLight = Color(0xFF17171B);
  static const Color textSecondaryLight = Color(0xFF74727A);
  static const Color textPrimaryDark = Color(0xFFF3F1EA);
  static const Color textSecondaryDark = Color(0xFFA6B1BF);

  // Semantic
  static const Color success = Color(0xFF3D7A5C);
  static const Color warning = Color(0xFFB8852F);
  static const Color error = Color(0xFFB54A4A);
  static const Color premiumGold = Color(0xFF9A7B3C);

  static const Color navy = textPrimaryLight;
  static const Color navyMid = Color(0xFF2A3644);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: accent,
    onPrimary: Color(0xFFFAFAF8),
    primaryContainer: accentMuted,
    onPrimaryContainer: textPrimaryLight,
    secondary: accent,
    onSecondary: Color(0xFFFAFAF8),
    secondaryContainer: accentMuted,
    onSecondaryContainer: textPrimaryLight,
    tertiary: coral,
    onTertiary: textPrimaryLight,
    error: error,
    onError: Color(0xFFFAFAF8),
    surface: lightSurface,
    onSurface: textPrimaryLight,
    onSurfaceVariant: textSecondaryLight,
    outline: lightBorder,
    outlineVariant: Color(0xFFEFECE6),
    surfaceContainerHighest: lightSurfaceAlt,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: accentSoft,
    onPrimary: darkBackground,
    primaryContainer: Color(0xFF243D5C),
    onPrimaryContainer: textPrimaryDark,
    secondary: accentSoft,
    onSecondary: darkBackground,
    secondaryContainer: darkSurfaceAlt,
    onSecondaryContainer: textPrimaryDark,
    tertiary: coral,
    onTertiary: darkBackground,
    error: Color(0xFFD98989),
    onError: darkBackground,
    surface: darkSurface,
    onSurface: textPrimaryDark,
    onSurfaceVariant: textSecondaryDark,
    outline: darkBorder,
    outlineVariant: Color(0xFF2C3A4A),
    surfaceContainerHighest: darkSurfaceAlt,
  );
}