import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Rounded surface card with optional tap handling and subtle elevation.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
    this.semanticLabel,
    this.border,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final String? semanticLabel;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background = color ?? theme.cardColor;
    final side = border is Border
        ? (border! as Border).top
        : BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          );

    final content = Material(
      color: background,
      elevation: AppElevation.low,
      shadowColor: AppColors.navy.withValues(alpha: isDark ? 0.35 : 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: side,
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );

    return Semantics(
      container: onTap == null,
      button: onTap != null,
      label: semanticLabel,
      child: content,
    );
  }
}
