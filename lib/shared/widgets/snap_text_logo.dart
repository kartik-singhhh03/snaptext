import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Compact brand mark: camera-scan icon composition + gradient tile.
class SnapTextLogo extends StatelessWidget {
  const SnapTextLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'SnapText logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navyMid, AppColors.accent],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.document_scanner_outlined,
              color: Colors.white.withValues(alpha: 0.95),
              size: size * 0.52,
            ),
            Positioned(
              right: size * 0.16,
              bottom: size * 0.16,
              child: Icon(
                Icons.text_fields_rounded,
                color: AppColors.accentSoft,
                size: size * 0.28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
