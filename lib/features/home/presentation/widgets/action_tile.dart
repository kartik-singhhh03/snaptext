import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_card.dart';

/// Large tappable action card used on the home screen.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.emphasized = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppCard(
      onTap: onTap,
      semanticLabel: '$title. $subtitle',
      padding: EdgeInsets.all(emphasized ? AppSpacing.lg : AppSpacing.md),
      color: emphasized ? scheme.primary : null,
      border: emphasized ? Border.all(color: Colors.transparent) : null,
      child: Row(
        children: [
          Container(
            width: emphasized ? 56 : 48,
            height: emphasized ? 56 : 48,
            decoration: BoxDecoration(
              color: emphasized
                  ? Colors.white.withValues(alpha: 0.16)
                  : scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(
              icon,
              color: emphasized ? Colors.white : scheme.primary,
              size: emphasized ? 28 : 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: emphasized ? Colors.white : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: emphasized
                        ? Colors.white.withValues(alpha: 0.82)
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: emphasized
                ? Colors.white.withValues(alpha: 0.85)
                : scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
