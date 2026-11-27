import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snaptext/core/theme/app_colors.dart';
import 'package:snaptext/shared/widgets/snap_text_logo.dart';
import 'package:snaptext/shared/widgets/snap_text_wordmark.dart';

void main() {
  testWidgets('SnapTextLogo exposes semantics and paints mark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: SnapTextLogo(size: 48)),
        ),
      ),
    );
    expect(find.bySemanticsLabel('SnapText logo'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('SnapTextLogo works without plate', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SnapTextLogo(size: 32, showPlate: false),
        ),
      ),
    );
    expect(find.byType(SnapTextLogo), findsOneWidget);
  });

  testWidgets('SnapTextWordmark renders brand spelling', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SnapTextWordmark()),
      ),
    );
    expect(find.bySemanticsLabel('SnapText'), findsOneWidget);
    expect(find.textContaining('Snap'), findsOneWidget);
    expect(find.textContaining('Text'), findsOneWidget);
  });

  test('mark painter shouldRepaint only on color change', () {
    const a = SnapTextMarkPainter(
      pageColor: AppColors.accent,
      barColor: AppColors.lightBackground,
      foldColor: AppColors.lightBackground,
      tipColor: AppColors.coral,
    );
    const b = SnapTextMarkPainter(
      pageColor: AppColors.accent,
      barColor: AppColors.lightBackground,
      foldColor: AppColors.lightBackground,
      tipColor: AppColors.coral,
    );
    const c = SnapTextMarkPainter(
      pageColor: AppColors.accentSoft,
      barColor: AppColors.lightBackground,
      foldColor: AppColors.lightBackground,
      tipColor: AppColors.coral,
    );
    expect(a.shouldRepaint(b), isFalse);
    expect(a.shouldRepaint(c), isTrue);
  });
}
