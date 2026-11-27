import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_selection_service.dart';
import 'package:snaptext/services/image/image_storage_service.dart';

import '../helpers/fake_image_selection_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('replaceExisting deletes previous selection files', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final root = await Directory.systemTemp.createTemp('snaptext_replace_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    final first = File('${root.path}${Platform.pathSeparator}first.jpg')
      ..writeAsBytesSync(List<int>.filled(32, 1));
    final second = File('${root.path}${Platform.pathSeparator}second.jpg')
      ..writeAsBytesSync(List<int>.filled(32, 2));

    final fake = FakeImageSelectionService();
    fake.singleResult = ImagePickSingle(XFile(first.path));

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageSelectionServiceProvider.overrideWithValue(fake),
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: root),
        ),
      ],
    );
    addTearDown(container.dispose);

    final ok1 =
        await container.read(imageSelectionProvider.notifier).importSingleImage();
    expect(ok1, isTrue);
    final firstSaved =
        container.read(imageSelectionProvider).images.single.filePath;
    expect(File(firstSaved).existsSync(), isTrue);

    fake.singleResult = ImagePickSingle(XFile(second.path));
    final ok2 =
        await container.read(imageSelectionProvider.notifier).importSingleImage();
    expect(ok2, isTrue);
    final secondSaved =
        container.read(imageSelectionProvider).images.single.filePath;
    expect(File(secondSaved).existsSync(), isTrue);
    expect(File(firstSaved).existsSync(), isFalse);
  });
}