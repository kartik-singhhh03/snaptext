import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/ocr/ocr_service_provider.dart';
import '../../../services/ocr/quality/ocr_quality.dart';
import '../../../services/verify/geometry_mapping.dart';
import '../../../services/verify/verify_session.dart';
import '../../../shared/widgets/app_button.dart';

/// SnapText Verify — compare OCR lines to the original scan (offline).
class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key});

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  final _editController = TextEditingController();

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ocr = ref.watch(ocrSessionProvider);
    final verify = ref.watch(verifySessionProvider);
    final results = ocr.results;

    if (results.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('SnapText Verify')),
        body: const Center(child: Text('No OCR result to verify yet.')),
      );
    }

    final pageIndex = verify.pageIndex.clamp(0, results.length - 1);
    final page = results[pageIndex];
    final qualities = ref.read(verifySessionProvider.notifier).qualitiesFor(page);
    final selected = verify.selectedLineIndex;
    final sourcePath = page.sourceImagePath;
    final sourceFile = File(sourcePath);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SnapText Verify'),
        actions: [
          if (results.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Center(
                child: Text(
                  'Page ${pageIndex + 1}/${results.length}',
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                OcrQualityAssessor.pageSummary(qualities),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final displayRect = Offset.zero &
                        Size(constraints.maxWidth, constraints.maxHeight);
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: ColoredBox(
                        color: theme.brightness == Brightness.dark
                            ? AppColors.darkSurfaceAlt
                            : AppColors.lightSurfaceAlt,
                        child: sourceFile.existsSync()
                            ? Image.file(
                                sourceFile,
                                fit: BoxFit.contain,
                                frameBuilder:
                                    (context, child, frame, wasSync) {
                                  return _SourceWithHighlight(
                                    image: child,
                                    displayRect: displayRect,
                                    sourceFile: sourceFile,
                                    selectedBox: selected != null &&
                                            selected >= 0 &&
                                            selected < qualities.length
                                        ? qualities[selected].line.boundingBox
                                        : null,
                                  );
                                },
                                errorBuilder: (_, _, _) => const Center(
                                  child: Text('Could not load source image'),
                                ),
                              )
                            : const Center(child: Text('Source image missing')),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              flex: 5,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: qualities.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final q = qualities[index];
                  final reviewed = ref
                      .read(verifySessionProvider.notifier)
                      .isReviewed(page, index);
                  final text = ref
                      .read(verifySessionProvider.notifier)
                      .displayLineText(page, index, q.line);
                  final selectedLine = selected == index;
                  return ListTile(
                    selected: selectedLine,
                    title: Text(text),
                    subtitle: Text(
                      [
                        if (q.label == OcrQualityLabel.reviewRecommended)
                          'Review recommended',
                        if (q.label == OcrQualityLabel.looksClear) 'Looks clear',
                        if (reviewed) 'Reviewed',
                        if (q.line.confidence != null)
                          'conf ${q.line.confidence!.toStringAsFixed(2)}',
                      ].join(' · '),
                    ),
                    onTap: () {
                      ref.read(verifySessionProvider.notifier).selectLine(index);
                      _editController.text = text;
                    },
                    trailing: IconButton(
                      tooltip: 'Mark reviewed',
                      onPressed: () => ref
                          .read(verifySessionProvider.notifier)
                          .markLineReviewed(page, index),
                      icon: Icon(
                        reviewed
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        color: reviewed ? AppColors.success : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (selected != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: TextField(
                  controller: _editController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Correct this line',
                    helperText: 'Original OCR text is kept for comparison.',
                  ),
                  onChanged: (value) {
                    ref.read(verifySessionProvider.notifier).editLine(
                          page,
                          selected,
                          value,
                        );
                  },
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      variant: AppButtonVariant.outline,
                      label: 'Next uncertain',
                      onPressed: () {
                        final next = ref
                            .read(verifySessionProvider.notifier)
                            .nextUncertainLine(page);
                        if (next == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No remaining uncertain lines'),
                            ),
                          );
                          return;
                        }
                        ref.read(verifySessionProvider.notifier).selectLine(next);
                        _editController.text = ref
                            .read(verifySessionProvider.notifier)
                            .displayLineText(page, next, qualities[next].line);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: 'Apply & Editor',
                      onPressed: () {
                        ref
                            .read(verifySessionProvider.notifier)
                            .applyCorrectionsToOcrSession();
                        context.push(AppRoutes.editor);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceWithHighlight extends StatelessWidget {
  const _SourceWithHighlight({
    required this.image,
    required this.displayRect,
    required this.sourceFile,
    required this.selectedBox,
  });

  final Widget image;
  final Rect displayRect;
  final File sourceFile;
  final Rect? selectedBox;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Size?>(
      future: _decodeSize(sourceFile),
      builder: (context, snap) {
        final sourceSize = snap.data;
        return Stack(
          fit: StackFit.expand,
          children: [
            image,
            if (selectedBox != null && sourceSize != null)
              CustomPaint(
                painter: _HighlightPainter(
                  box: GeometryMapping.mapBoxToDisplay(
                    sourceBox: selectedBox!,
                    sourceSize: sourceSize,
                    displayRect: displayRect,
                  ),
                  color: AppColors.coral.withValues(alpha: 0.45),
                ),
              ),
          ],
        );
      },
    );
  }

  static Future<Size?> _decodeSize(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      return Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }
}

class _HighlightPainter extends CustomPainter {
  _HighlightPainter({required this.box, required this.color});
  final Rect box;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(4)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _HighlightPainter oldDelegate) =>
      oldDelegate.box != box || oldDelegate.color != color;
}
