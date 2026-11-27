import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/core/constants/app_constants.dart';
import 'package:snaptext/services/documents/database/app_database.dart';
import 'package:snaptext/services/documents/database/database_schema.dart';
import 'package:snaptext/services/documents/storage/document_file_storage.dart';
import 'package:snaptext/services/image/image_storage_service.dart';
import 'package:snaptext/services/privacy/local_data_wipe_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureSqfliteFfi);

  test(
    'wipeLocalData removes database, document files, and selection prefs',
    () async {
      SharedPreferences.setMockInitialValues({
        LocalDataWipeService.selectedImagesPrefsKey: '[]',
        AppConstants.ocrLanguageKey: 'Hindi',
        AppConstants.themePreferenceKey: 'dark',
      });
      final prefs = await SharedPreferences.getInstance();

      final root = await Directory.systemTemp.createTemp('snaptext_wipe_');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final dbPath =
          p.join(root.path, 'SnapText', DatabaseSchema.databaseFileName);
      await Directory(p.dirname(dbPath)).create(recursive: true);
      final database = AppDatabase(
        databaseFactory: databaseFactoryFfi,
        databaseFilePath: dbPath,
      );
      await database.database;

      final docsDir = Directory(
        p.join(root.path, DocumentFileStorage.documentsRelativeRoot, 'doc1'),
      );
      await docsDir.create(recursive: true);
      await File(p.join(docsDir.path, 'page.jpg')).writeAsBytes([1, 2, 3]);

      final imageStorage = ImageStorageService(documentsDirectory: root);
      final imgDir =
          Directory(p.join(root.path, ImageStorageService.relativeImagesDir));
      await imgDir.create(recursive: true);
      await File(p.join(imgDir.path, 'sel.jpg')).writeAsBytes([9]);

      final wipe = LocalDataWipeService(
        database: database,
        imageStorage: imageStorage,
        documentsDirectory: () => root,
        temporaryDirectory: () => root,
      );
      await wipe.wipeLocalData(prefs);

      expect(File(dbPath).existsSync(), isFalse);
      expect(docsDir.existsSync(), isFalse);
      expect(
        prefs.containsKey(LocalDataWipeService.selectedImagesPrefsKey),
        isFalse,
      );
      expect(prefs.containsKey(AppConstants.ocrLanguageKey), isFalse);
      expect(prefs.getString(AppConstants.themePreferenceKey), 'dark');
    },
  );
}