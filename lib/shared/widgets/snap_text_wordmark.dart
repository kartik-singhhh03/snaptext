import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_typography.dart';

/// Compact SnapText wordmark — Manrope "Snap" + Instrument Serif "Text".
class SnapTextWordmark extends StatelessWidget {
  const SnapTextWordmark({
    super.key,
    this.style,
    this.editorial = true,
  });

  final TextStyle? style;

  /// When true, renders "Text" in Instrument Serif Italic.
  final bool editorial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = style ??
        theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        );
    final serif = AppTypography.editorialAccent(
      brightness: theme.brightness,
      fontSize: (base?.fontSize ?? 20) + 1,
      color: base?.color,
    );

    final mark = editorial
        ? Text.rich(
            TextSpan(
              style: base,
              children: [
                const TextSpan(text: 'Snap'),
                TextSpan(text: 'Text', style: serif),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        : Text(
            AppConstants.appName,
            style: base,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );

    return Semantics(
      header: true,
      label: AppConstants.appName,
      excludeSemantics: true,
      child: mark,
    );
  }
}
