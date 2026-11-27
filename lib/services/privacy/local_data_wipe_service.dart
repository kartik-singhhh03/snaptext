import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../documents/database/app_database.dart';
import '../documents/database/database_schema.dart';
import '../documents/storage/document_file_storage.dart';
import '../image/image_storage_service.dart';

/// Deletes app-private SnapText data (documents DB, images, temp exports, prefs).
class LocalDataWipeService {
  LocalDataWipeService({
    required this.database,
    required this.imageStorage,
    this.documentsDirectory,
    this.temporaryDirectory,
  });

  final AppDatabase database;
  final ImageStorageService imageStorage;
  final Directory? Function()? documentsDirectory;
  final Directory? Function()? temporaryDirectory;

  static const selectedImagesPrefsKey = 'selected_images_v1';

  Future<void> wipeLocalData(SharedPreferences prefs) async {
    await database.close();

    final root =
        documentsDirectory?.call() ?? await getApplicationDocumentsDirectory();

    await _deleteQuietly(
      File(p.join(root.path, 'SnapText', DatabaseSchema.databaseFileName)),
    );
    await _deleteQuietly(
      Directory(p.join(root.path, DocumentFileStorage.documentsRelativeRoot)),
    );
    await imageStorage.deleteAllTemporarySelections();
    final tempRoot =
        temporaryDirectory?.call() ?? await getTemporaryDirectory();
    await _deleteQuietly(Directory(p.join(tempRoot.path, 'SnapText')));

    await prefs.remove(selectedImagesPrefsKey);
    await prefs.remove(AppConstants.ocrLanguageKey);
    // Keep theme preference — appearance is not user content.
  }

  Future<void> _deleteQuietly(FileSystemEntity entity) async {
    try {
      if (await entity.exists()) {
        await entity.delete(recursive: true);
      }
    } catch (_) {}
  }
}