import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Official SnapText mark — folded page + negative-space text bars.
///
/// Matches `brand/final/snaptext_mark.svg`. No Material Icons fallback.
class SnapTextLogo extends StatelessWidget {
  const SnapTextLogo({
    super.key,
    this.size = 36,
    this.showPlate = true,
  });

  final double size;

  /// When true, draws a Quiet Paper plate behind the mark.
  final bool showPlate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final page = isDark ? AppColors.accentSoft : AppColors.accent;
    final bars = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final fold = isDark ? AppColors.darkSurface : AppColors.lightBackground;
    final tip = AppColors.coral;
    final plateFill = isDark ? AppColors.darkSurfaceAlt : AppColors.accentMuted;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Semantics(
      label: 'SnapText logo',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: showPlate
              ? BoxDecoration(
                  color: plateFill,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: border),
                )
              : const BoxDecoration(),
          child: CustomPaint(
            painter: SnapTextMarkPainter(
              pageColor: page,
              barColor: bars,
              foldColor: fold,
              tipColor: tip,
            ),
          ),
        ),
      ),
    );
  }
}

/// Vector mark painter (108-unit design space).
class SnapTextMarkPainter extends CustomPainter {
  const SnapTextMarkPainter({
    required this.pageColor,
    required this.barColor,
    required this.foldColor,
    required this.tipColor,
  });

  final Color pageColor;
  final Color barColor;
  final Color foldColor;
  final Color tipColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 108.0;
    canvas.save();
    canvas.scale(scale, scale);

    final pagePaint = Paint()
      ..color = pageColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final foldPaint = Paint()
      ..color = foldColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final tipPaint = Paint()
      ..color = tipColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final barPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Folded page body.
    final page = Path()
      ..moveTo(24, 22)
      ..lineTo(70, 22)
      ..lineTo(84, 36)
      ..lineTo(84, 86)
      ..arcToPoint(
        const Offset(78, 92),
        radius: const Radius.circular(6),
      )
      ..lineTo(30, 92)
      ..arcToPoint(
        const Offset(24, 86),
        radius: const Radius.circular(6),
      )
      ..close();
    canvas.drawPath(page, pagePaint);

    // Fold flap (ivory).
    canvas.drawPath(
      Path()
        ..moveTo(70, 22)
        ..lineTo(70, 36)
        ..lineTo(84, 36)
        ..close(),
      foldPaint,
    );

    // Coral fold tip accent.
    canvas.drawPath(
      Path()
        ..moveTo(78, 28)
        ..lineTo(84, 36)
        ..lineTo(78, 36)
        ..close(),
      tipPaint,
    );

    // Negative-space text bars.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 42, 40, 6),
        const Radius.circular(2),
      ),
      barPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 54, 32, 6),
        const Radius.circular(2),
      ),
      barPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 66, 24, 6),
        const Radius.circular(2),
      ),
      barPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SnapTextMarkPainter oldDelegate) {
    return oldDelegate.pageColor != pageColor ||
        oldDelegate.barColor != barColor ||
        oldDelegate.foldColor != foldColor ||
        oldDelegate.tipColor != tipColor;
  }
}
