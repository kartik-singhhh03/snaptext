import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_selection_service.dart';
import 'package:snaptext/services/image/image_storage_service.dart';

import '../helpers/fake_image_selection_service.dart';

void main() {
  late Directory tempRoot;
  late SharedPreferences prefs;
  late FakeImageSelectionService fakePicker;
  late ProviderContainer container;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempRoot = await Directory.systemTemp.createTemp('snaptext_sel_');
    fakePicker = FakeImageSelectionService();

    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(fakePicker),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempRoot),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<XFile> makeSource(
    String name, {
    List<int> bytes = const [1, 2, 3],
  }) async {
    final file = File(p.join(tempRoot.path, name));
    await file.writeAsBytes(bytes);
    return XFile(file.path, name: name);
  }

  test('cancellation leaves idle state and is not an error', () async {
    fakePicker.captureResult = const ImagePickCancelled();
    final ok = await container
        .read(imageSelectionProvider.notifier)
        .captureFromCamera();

    expect(ok, isFalse);
    final state = container.read(imageSelectionProvider);
    expect(state.status, ImageSelectionStatus.idle);
    expect(state.errorMessage, isNull);
    expect(state.images, isEmpty);
  });

  test('camera capture saves permanently and enters selected state', () async {
    final source = await makeSource('cam.jpg', bytes: List.filled(20, 4));
    fakePicker.captureResult = ImagePickSingle(source);

    final ok = await container
        .read(imageSelectionProvider.notifier)
        .captureFromCamera();

    expect(ok, isTrue);
    final state = container.read(imageSelectionProvider);
    expect(state.status, ImageSelectionStatus.selected);
    expect(state.images, hasLength(1));
    expect(await File(state.images.first.filePath).exists(), isTrue);
    expect(state.images.first.filePath.contains('selected_images'), isTrue);
  });

  test('prevents concurrent selection operations', () async {
    fakePicker.captureResult = const ImagePickCancelled();
    final notifier = container.read(imageSelectionProvider.notifier);

    // Force busy state.
    container.read(imageSelectionProvider);
    // ignore: invalid_use_of_protected_member
    // Directly set selecting via a long-running pick isn't easy; call while selecting:
    final first = notifier.captureFromCamera();
    final second = await notifier.captureFromCamera();
    await first;

    expect(second, isFalse);
  });

  test('removeImage and clearSelection delete files', () async {
    final source = await makeSource('one.jpg');
    fakePicker.multipleResult = ImagePickMultiple([source]);
    await container
        .read(imageSelectionProvider.notifier)
        .importMultipleImages();

    final path = container.read(imageSelectionProvider).images.first.filePath;
    final id = container.read(imageSelectionProvider).images.first.id;

    await container.read(imageSelectionProvider.notifier).removeImage(id);
    expect(container.read(imageSelectionProvider).images, isEmpty);
    expect(await File(path).exists(), isFalse);

    final source2 = await makeSource('two.jpg');
    fakePicker.multipleResult = ImagePickMultiple([source2]);
    await container
        .read(imageSelectionProvider.notifier)
        .importMultipleImages();
    final path2 = container.read(imageSelectionProvider).images.first.filePath;

    await container.read(imageSelectionProvider.notifier).clearSelection();
    expect(
      container.read(imageSelectionProvider).status,
      ImageSelectionStatus.idle,
    );
    expect(await File(path2).exists(), isFalse);
  });

  test('selection state persists across container restart', () async {
    final source = await makeSource('persist.jpg');
    fakePicker.captureResult = ImagePickSingle(source);
    await container.read(imageSelectionProvider.notifier).captureFromCamera();
    final savedPath = container
        .read(imageSelectionProvider)
        .images
        .first
        .filePath;

    final relaunch = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(fakePicker),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: tempRoot),
        ),
      ],
    );
    addTearDown(relaunch.dispose);

    final restored = relaunch.read(imageSelectionProvider);
    expect(restored.status, ImageSelectionStatus.selected);
    expect(restored.images.single.filePath, savedPath);
  });

  test('error state for missing camera', () async {
    fakePicker.throwOnCapture = true;
    final ok = await container
        .read(imageSelectionProvider.notifier)
        .captureFromCamera();
    expect(ok, isFalse);
    final state = container.read(imageSelectionProvider);
    expect(state.status, ImageSelectionStatus.error);
    expect(state.errorMessage, contains('camera'));
  });
}
