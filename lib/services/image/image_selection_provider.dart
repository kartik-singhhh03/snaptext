import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/theme_controller.dart';
import '../capture/document_capture_service.dart';
import 'image_orientation_service.dart';
import 'image_selection_service.dart';
import 'image_storage_service.dart';
import 'selected_image.dart';

enum ImageSelectionStatus { idle, selecting, selected, saving, error }

class ImageSelectionState {
  const ImageSelectionState({
    this.status = ImageSelectionStatus.idle,
    this.images = const [],
    this.activeImageId,
    this.errorMessage,
    this.recoveredFromLostData = false,
  });

  final ImageSelectionStatus status;
  final List<SelectedImage> images;
  final String? activeImageId;
  final String? errorMessage;
  final bool recoveredFromLostData;

  bool get isBusy =>
      status == ImageSelectionStatus.selecting ||
      status == ImageSelectionStatus.saving;

  bool get hasImages => images.isNotEmpty;

  SelectedImage? get activeImage {
    if (images.isEmpty) return null;
    for (final image in images) {
      if (image.id == activeImageId) return image;
    }
    return images.first;
  }

  ImageSelectionState copyWith({
    ImageSelectionStatus? status,
    List<SelectedImage>? images,
    String? activeImageId,
    bool clearActiveImageId = false,
    String? errorMessage,
    bool clearError = false,
    bool? recoveredFromLostData,
  }) {
    return ImageSelectionState(
      status: status ?? this.status,
      images: images ?? this.images,
      activeImageId: clearActiveImageId
          ? null
          : (activeImageId ?? this.activeImageId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      recoveredFromLostData:
          recoveredFromLostData ?? this.recoveredFromLostData,
    );
  }
}

final imageSelectionServiceProvider = Provider<ImageSelectionService>((ref) {
  return ImageSelectionService();
});

final imageStorageServiceProvider = Provider<ImageStorageService>((ref) {
  return ImageStorageService();
});

final imageSelectionProvider =
    NotifierProvider<ImageSelectionController, ImageSelectionState>(
      ImageSelectionController.new,
    );

class ImageSelectionController extends Notifier<ImageSelectionState> {
  static const _prefsKey = 'selected_images_v1';

  ImageSelectionService get _picker => ref.read(imageSelectionServiceProvider);
  ImageStorageService get _storage => ref.read(imageStorageServiceProvider);
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  final ImageOrientationService _orientation = const ImageOrientationService();

  @override
  ImageSelectionState build() {
    final restored = _restoreFromPrefs();
    if (restored.isEmpty) {
      return const ImageSelectionState();
    }
    return ImageSelectionState(
      status: ImageSelectionStatus.selected,
      images: restored,
      activeImageId: restored.first.id,
    );
  }

  List<SelectedImage> _restoreFromPrefs() {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final restored = decoded
          .map(
            (item) =>
                SelectedImage.fromJson(Map<String, Object?>.from(item as Map)),
          )
          .where((image) => File(image.filePath).existsSync())
          .toList(growable: false);
      if (restored.length != decoded.length) {
        // Persist pruned list asynchronously without blocking build().
        Future.microtask(() async {
          if (!ref.mounted) return;
          await _prefs.setString(
            _prefsKey,
            jsonEncode(restored.map((image) => image.toJson()).toList()),
          );
        });
      }
      return restored;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persist() async {
    final payload = state.images.map((image) => image.toJson()).toList();
    await _prefs.setString(_prefsKey, jsonEncode(payload));
  }

  Future<SelectedImage?> _persistFile(XFile file) async {
    final path = await _storage.saveImagePermanently(file);
    final size = await _storage.fileSizeBytes(path);
    final id = p.basenameWithoutExtension(path);
    return SelectedImage(
      id: id,
      filePath: path,
      fileName: p.basename(path),
      fileSizeBytes: size,
      createdAt: DateTime.now().toUtc(),
      originalFilePath: path,
      rotationQuarterTurns: 0,
    );
  }

  /// Rotate the active image by ±1 quarter turn (90°). Original file is kept.
  Future<bool> rotateActive({required int quarterTurnsDelta}) async {
    if (state.isBusy) return false;
    final active = state.activeImage;
    if (active == null) return false;

    state = state.copyWith(
      status: ImageSelectionStatus.saving,
      clearError: true,
    );

    try {
      final nextTurns = ImageOrientationService.normalizeQuarterTurns(
        active.rotationQuarterTurns + quarterTurnsDelta,
      );
      final working = await _orientation.writeRotatedWorkingCopy(
        originalPath: active.sourcePath,
        quarterTurns: nextTurns,
        existingWorkingPath:
            active.isRotatedDerivative ? active.filePath : null,
      );
      final size = await _storage.fileSizeBytes(working.path);
      final updated = active.copyWith(
        filePath: working.path,
        fileName: p.basename(working.path),
        fileSizeBytes: size,
        originalFilePath: active.sourcePath,
        rotationQuarterTurns: nextTurns,
      );

      final nextImages = [
        for (final image in state.images)
          if (image.id == active.id) updated else image,
      ];

      state = state.copyWith(
        status: ImageSelectionStatus.selected,
        images: nextImages,
        activeImageId: updated.id,
        clearError: true,
      );
      await _persist();
      return true;
    } catch (_) {
      state = state.copyWith(
        status: ImageSelectionStatus.error,
        errorMessage: 'Could not rotate the image. Please try again.',
      );
      return false;
    }
  }

  Future<bool> captureFromCamera() async {
    if (state.isBusy) return false;
    state = state.copyWith(
      status: ImageSelectionStatus.selecting,
      clearError: true,
      recoveredFromLostData: false,
    );

    final result = await _picker.captureImageResult();
    return _handlePickResult(result, replaceExisting: true);
  }

  /// Android Document Scanner when available; otherwise system camera.
  Future<bool> captureDocumentScan({int pageLimit = 10}) async {
    if (state.isBusy) return false;
    state = state.copyWith(
      status: ImageSelectionStatus.selecting,
      clearError: true,
      recoveredFromLostData: false,
    );

    final capture = DocumentCaptureService(imageSelection: _picker);
    final result = await capture.captureDocumentPages(pageLimit: pageLimit);
    return _handlePickResult(result, replaceExisting: true);
  }

  Future<bool> importSingleImage() async {
    if (state.isBusy) return false;
    state = state.copyWith(
      status: ImageSelectionStatus.selecting,
      clearError: true,
      recoveredFromLostData: false,
    );

    final result = await _picker.pickSingleImageResult();
    return _handlePickResult(result, replaceExisting: true);
  }

  Future<bool> importMultipleImages({bool append = false}) async {
    if (state.isBusy) return false;
    state = state.copyWith(
      status: ImageSelectionStatus.selecting,
      clearError: true,
      recoveredFromLostData: false,
    );

    final result = await _picker.pickMultipleImagesResult();
    return _handlePickResult(result, replaceExisting: !append);
  }

  Future<bool> _handlePickResult(
    ImagePickResult result, {
    required bool replaceExisting,
  }) async {
    switch (result) {
      case ImagePickCancelled():
        state = state.copyWith(
          status: state.hasImages
              ? ImageSelectionStatus.selected
              : ImageSelectionStatus.idle,
          clearError: true,
        );
        return false;
      case ImagePickFailure(:final message):
        state = state.copyWith(
          status: ImageSelectionStatus.error,
          errorMessage: message,
        );
        return false;
      case ImagePickSingle(:final file):
        return _saveFiles([file], replaceExisting: replaceExisting);
      case ImagePickMultiple(:final files):
        return _saveFiles(files, replaceExisting: replaceExisting);
    }
  }

  Future<bool> _saveFiles(
    List<XFile> files, {
    required bool replaceExisting,
  }) async {
    state = state.copyWith(
      status: ImageSelectionStatus.saving,
      clearError: true,
    );

    try {
      final previous = List<SelectedImage>.from(state.images);
      final saved = <SelectedImage>[];
      for (final file in files) {
        final image = await _persistFile(file);
        if (image != null) {
          // Deduplicate by absolute path.
          if (saved.any((item) => item.filePath == image.filePath)) continue;
          saved.add(image);
        }
      }

      if (saved.isEmpty) {
        state = state.copyWith(
          status: ImageSelectionStatus.error,
          errorMessage: 'No valid images were saved.',
        );
        return false;
      }

      final nextImages = replaceExisting
          ? saved
          : [
              ...state.images,
              ...saved.where(
                (image) =>
                    !state.images.any((existing) => existing.id == image.id),
              ),
            ];

      if (replaceExisting && previous.isNotEmpty) {
        final keepPaths = <String>{
          for (final image in nextImages) ...[
            image.filePath,
            image.sourcePath,
          ],
        };
        for (final image in previous) {
          if (!keepPaths.contains(image.filePath)) {
            await _storage.deleteImage(image.filePath);
          }
          if (image.isRotatedDerivative &&
              !keepPaths.contains(image.sourcePath)) {
            await _storage.deleteImage(image.sourcePath);
          }
        }
      }

      state = state.copyWith(
        status: ImageSelectionStatus.selected,
        images: nextImages,
        activeImageId: nextImages.first.id,
        clearError: true,
      );
      await _persist();
      return true;
    } catch (error) {
      state = state.copyWith(
        status: ImageSelectionStatus.error,
        errorMessage: 'Could not save the selected images. Please try again.',
      );
      return false;
    }
  }

  void setActiveImage(String id) {
    if (!state.images.any((image) => image.id == id)) return;
    state = state.copyWith(activeImageId: id);
  }

  Future<void> removeImage(String id) async {
    SelectedImage? target;
    for (final image in state.images) {
      if (image.id == id) {
        target = image;
        break;
      }
    }
    if (target == null) return;

    await _storage.deleteImage(target.filePath);
    if (target.isRotatedDerivative) {
      await _storage.deleteImage(target.sourcePath);
    }
    final remaining = state.images
        .where((image) => image.id != id)
        .toList(growable: false);

    if (remaining.isEmpty) {
      state = const ImageSelectionState();
    } else {
      final activeStillExists = remaining.any(
        (image) => image.id == state.activeImageId,
      );
      state = state.copyWith(
        status: ImageSelectionStatus.selected,
        images: remaining,
        activeImageId: activeStillExists
            ? state.activeImageId
            : remaining.first.id,
        clearError: true,
      );
    }
    await _persist();
  }

  Future<void> clearSelection({bool deleteFiles = true}) async {
    if (deleteFiles) {
      for (final image in state.images) {
        await _storage.deleteImage(image.filePath);
        if (image.isRotatedDerivative) {
          await _storage.deleteImage(image.sourcePath);
        }
      }
    }
    state = const ImageSelectionState();
    await _prefs.remove(_prefsKey);
  }

  Future<void> clearError() async {
    state = state.copyWith(
      status: state.hasImages
          ? ImageSelectionStatus.selected
          : ImageSelectionStatus.idle,
      clearError: true,
    );
  }

  /// Android MainActivity destruction recovery. Safe no-op when empty.
  Future<bool> recoverLostData() async {
    if (state.isBusy) return false;

    try {
      final response = await _picker.retrieveLostData();
      if (response.isEmpty) return false;

      if (response.exception != null && response.files == null) {
        state = state.copyWith(
          status: ImageSelectionStatus.error,
          errorMessage:
              response.exception?.message ??
              'Could not recover the previous image selection.',
        );
        return false;
      }

      final files = <XFile>[
        if (response.file != null) response.file!,
        ...?response.files,
      ];

      // Deduplicate by path.
      final unique = <String, XFile>{};
      for (final file in files) {
        unique[file.path] = file;
      }
      if (unique.isEmpty) return false;

      final ok = await _saveFiles(
        unique.values.toList(growable: false),
        replaceExisting: true,
      );
      if (ok) {
        state = state.copyWith(recoveredFromLostData: true);
      }
      return ok;
    } catch (error) {
      state = state.copyWith(
        status: ImageSelectionStatus.error,
        errorMessage: 'Lost-data recovery failed: $error',
      );
      return false;
    }
  }
}
