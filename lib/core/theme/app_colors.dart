import 'package:material_ui/material_ui.dart';

/// SnapText colour tokens — deep navy primary, soft blue accent, off-white surfaces.
abstract final class AppColors {
  // Brand
  static const Color navy = Color(0xFF0B1F3A);
  static const Color navyMid = Color(0xFF15325A);
  static const Color accent = Color(0xFF4A90D9);
  static const Color accentSoft = Color(0xFF7EB6F0);
  static const Color accentMuted = Color(0xFFD6E8F8);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEEF2F7);
  static const Color lightBorder = Color(0xFFD8E0EA);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF081426);
  static const Color darkSurface = Color(0xFF102038);
  static const Color darkSurfaceAlt = Color(0xFF17304F);
  static const Color darkBorder = Color(0xFF2A4060);

  // Text
  static const Color textPrimaryLight = Color(0xFF0F1C2E);
  static const Color textSecondaryLight = Color(0xFF5A6B80);
  static const Color textPrimaryDark = Color(0xFFF2F6FB);
  static const Color textSecondaryDark = Color(0xFFA8B7CB);

  // Semantic
  static const Color success = Color(0xFF2F9E6B);
  static const Color warning = Color(0xFFD0892C);
  static const Color error = Color(0xFFC44545);
  static const Color premiumGold = Color(0xFFC9A227);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: navy,
    onPrimary: Colors.white,
    primaryContainer: accentMuted,
    onPrimaryContainer: navy,
    secondary: accent,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE3F0FC),
    onSecondaryContainer: navyMid,
    tertiary: premiumGold,
    onTertiary: navy,
    error: error,
    onError: Colors.white,
    surface: lightSurface,
    onSurface: textPrimaryLight,
    onSurfaceVariant: textSecondaryLight,
    outline: lightBorder,
    outlineVariant: Color(0xFFE4EAF1),
    surfaceContainerHighest: lightSurfaceAlt,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: accentSoft,
    onPrimary: navy,
    primaryContainer: navyMid,
    onPrimaryContainer: accentMuted,
    secondary: accent,
    onSecondary: Colors.white,
    secondaryContainer: darkSurfaceAlt,
    onSecondaryContainer: accentMuted,
    tertiary: premiumGold,
    onTertiary: darkBackground,
    error: Color(0xFFE57373),
    onError: navy,
    surface: darkSurface,
    onSurface: textPrimaryDark,
    onSurfaceVariant: textSecondaryDark,
    outline: darkBorder,
    outlineVariant: Color(0xFF1E3350),
    surfaceContainerHighest: darkSurfaceAlt,
  );
}
