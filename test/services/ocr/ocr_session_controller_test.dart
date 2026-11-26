import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';
import 'package:snaptext/services/image/selected_image.dart';
import 'package:snaptext/services/ocr/fake_ocr_service.dart';
import 'package:snaptext/services/ocr/ocr_exception.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';
import 'package:snaptext/services/ocr/ocr_service_provider.dart';

import '../../helpers/fake_image_selection_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late SharedPreferences prefs;
  late FakeOcrService fakeOcr;
  late ProviderContainer container;
  late File imageA;
  late File imageB;
  late File imageC;

  SelectedImage selected(File file, String id) {
    return SelectedImage(
      id: id,
      filePath: file.path,
      fileName: file.uri.pathSegments.last,
      fileSizeBytes: file.lengthSync(),
      createdAt: DateTime.now(),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempDir = await Directory.systemTemp.createTemp('snaptext_ocr_session_');
    imageA = File('${tempDir.path}${Platform.pathSeparator}a.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    imageB = File('${tempDir.path}${Platform.pathSeparator}b.jpg')
      ..writeAsBytesSync([4, 5, 6]);
    imageC = File('${tempDir.path}${Platform.pathSeparator}c.jpg')
      ..writeAsBytesSync([7, 8, 9]);

    fakeOcr = FakeOcrService(
      responses: {
        imageA.path: 'Alpha',
        imageB.path: 'Bravo',
        imageC.path: 'Charlie',
      },
    );

    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(
          FakeImageSelectionService(),
        ),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempDir),
        ),
        ocrServiceProvider.overrideWithValue(fakeOcr),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('batch preserves order and reaches success', () async {
    final images = [
      selected(imageA, '1'),
      selected(imageB, '2'),
      selected(imageC, '3'),
    ];

    await container
        .read(ocrSessionProvider.notifier)
        .extractText(images: images);

    final state = container.read(ocrSessionProvider);
    expect(state.status, OcrStatus.success);
    expect(state.results.map((r) => r.fullText), ['Alpha', 'Bravo', 'Charlie']);
    expect(fakeOcr.calls.map((c) => c.$1), [
      imageA.path,
      imageB.path,
      imageC.path,
    ]);
  });

  test('partial batch failures continue and mark partialSuccess', () async {
    fakeOcr = FakeOcrService(
      responses: {imageA.path: 'Alpha', imageC.path: 'Charlie'},
      throwOnPath: (path, script) {
        if (path == imageB.path) {
          return const OcrProcessingException('boom');
        }
        return null;
      },
    );
    container.dispose();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(
          FakeImageSelectionService(),
        ),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempDir),
        ),
        ocrServiceProvider.overrideWithValue(fakeOcr),
      ],
    );

    await container
        .read(ocrSessionProvider.notifier)
        .extractText(
          images: [
            selected(imageA, '1'),
            selected(imageB, '2'),
            selected(imageC, '3'),
          ],
        );

    final state = container.read(ocrSessionProvider);
    expect(state.status, OcrStatus.partialSuccess);
    expect(state.results.map((r) => r.fullText), ['Alpha', 'Charlie']);
    expect(state.failedPaths, [imageB.path]);
  });

  test('cancellation between images stops further work', () async {
    final gate = Completer<void>();
    fakeOcr = FakeOcrService(
      responses: {imageA.path: 'Alpha', imageB.path: 'Bravo'},
      gate: gate,
    );
    container.dispose();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(
          FakeImageSelectionService(),
        ),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempDir),
        ),
        ocrServiceProvider.overrideWithValue(fakeOcr),
      ],
    );

    final future = container
        .read(ocrSessionProvider.notifier)
        .extractText(images: [selected(imageA, '1'), selected(imageB, '2')]);

    await Future<void>.delayed(Duration.zero);
    expect(container.read(ocrSessionProvider).status, OcrStatus.processing);
    container.read(ocrSessionProvider.notifier).cancel();
    gate.complete();
    await future;

    final state = container.read(ocrSessionProvider);
    expect(state.status, anyOf(OcrStatus.cancelled, OcrStatus.partialSuccess));
    expect(fakeOcr.recognizeCallCount, lessThanOrEqualTo(2));
  });

  test('duplicate extract while processing is ignored', () async {
    final gate = Completer<void>();
    fakeOcr = FakeOcrService(responses: {imageA.path: 'Alpha'}, gate: gate);
    container.dispose();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(
          FakeImageSelectionService(),
        ),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempDir),
        ),
        ocrServiceProvider.overrideWithValue(fakeOcr),
      ],
    );

    final first = container
        .read(ocrSessionProvider.notifier)
        .extractText(images: [selected(imageA, '1')]);
    final second = container
        .read(ocrSessionProvider.notifier)
        .extractText(images: [selected(imageA, '1')]);
    gate.complete();
    await Future.wait([first, second]);
    expect(fakeOcr.recognizeCallCount, 1);
  });

  test('noTextFound when recognition returns empty', () async {
    fakeOcr = FakeOcrService(emptyPaths: {imageA.path});
    container.dispose();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(
          FakeImageSelectionService(),
        ),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempDir),
        ),
        ocrServiceProvider.overrideWithValue(fakeOcr),
      ],
    );

    await container
        .read(ocrSessionProvider.notifier)
        .extractText(images: [selected(imageA, '1')]);

    expect(container.read(ocrSessionProvider).status, OcrStatus.noTextFound);
  });

  test('unsupported script transitions to error', () async {
    fakeOcr = FakeOcrService(supported: const [OcrScript.latin]);
    container.dispose();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(
          FakeImageSelectionService(),
        ),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempDir),
        ),
        ocrServiceProvider.overrideWithValue(fakeOcr),
      ],
    );

    container.read(ocrSessionProvider.notifier).setScript(OcrScript.devanagari);
    await container
        .read(ocrSessionProvider.notifier)
        .extractText(images: [selected(imageA, '1')]);

    final state = container.read(ocrSessionProvider);
    expect(state.status, OcrStatus.error);
    expect(state.errorMessage, contains('Devanagari'));
  });

  test('user edits survive result switching via editedTexts', () async {
    final images = [selected(imageA, '1'), selected(imageB, '2')];
    await container
        .read(ocrSessionProvider.notifier)
        .extractText(images: images);

    container.read(ocrSessionProvider.notifier).selectResult(0);
    container.read(ocrSessionProvider.notifier).updateDisplayedText('Edited A');
    container.read(ocrSessionProvider.notifier).selectResult(1);
    expect(container.read(ocrSessionProvider).displayText, 'Bravo');
    container.read(ocrSessionProvider.notifier).selectResult(0);
    expect(container.read(ocrSessionProvider).displayText, 'Edited A');
  });
}
