import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Outcome of an image pick/capture attempt.
///
/// Cancellation is represented by [cancelled] and is never an error.
sealed class ImagePickResult {
  const ImagePickResult();
}

class ImagePickCancelled extends ImagePickResult {
  const ImagePickCancelled();
}

class ImagePickSingle extends ImagePickResult {
  const ImagePickSingle(this.file);
  final XFile file;
}

class ImagePickMultiple extends ImagePickResult {
  const ImagePickMultiple(this.files);
  final List<XFile> files;
}

class ImagePickFailure extends ImagePickResult {
  const ImagePickFailure(this.message, {this.code});
  final String message;
  final String? code;
}

/// Thin wrapper around [ImagePicker] with cancellation-safe results.
class ImageSelectionService {
  ImageSelectionService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<XFile?> captureImage() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
        requestFullMetadata: false,
      );
    } on PlatformException catch (error) {
      throw ImageSelectionException._fromPlatform(error);
    }
  }

  Future<XFile?> pickSingleImage() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
        requestFullMetadata: false,
      );
    } on PlatformException catch (error) {
      throw ImageSelectionException._fromPlatform(error);
    }
  }

  Future<List<XFile>> pickMultipleImages() async {
    try {
      final files = await _picker.pickMultiImage(
        imageQuality: 95,
        requestFullMetadata: false,
      );
      return files;
    } on PlatformException catch (error) {
      throw ImageSelectionException._fromPlatform(error);
    }
  }

  Future<LostDataResponse> retrieveLostData() async {
    try {
      return await _picker.retrieveLostData();
    } on PlatformException catch (error) {
      throw ImageSelectionException._fromPlatform(error);
    }
  }

  Future<ImagePickResult> captureImageResult() async {
    try {
      final file = await captureImage();
      if (file == null) return const ImagePickCancelled();
      return ImagePickSingle(file);
    } on ImageSelectionException catch (error) {
      return ImagePickFailure(error.message, code: error.code);
    }
  }

  Future<ImagePickResult> pickSingleImageResult() async {
    try {
      final file = await pickSingleImage();
      if (file == null) return const ImagePickCancelled();
      return ImagePickSingle(file);
    } on ImageSelectionException catch (error) {
      return ImagePickFailure(error.message, code: error.code);
    }
  }

  Future<ImagePickResult> pickMultipleImagesResult() async {
    try {
      final files = await pickMultipleImages();
      if (files.isEmpty) return const ImagePickCancelled();
      return ImagePickMultiple(files);
    } on ImageSelectionException catch (error) {
      return ImagePickFailure(error.message, code: error.code);
    }
  }
}

class ImageSelectionException implements Exception {
  ImageSelectionException(this.message, {this.code});

  factory ImageSelectionException._fromPlatform(PlatformException error) {
    final code = error.code;
    final message = switch (code) {
      'camera_access_denied' || 'camera_access_denied_without_prompt' => 'Camera access was denied. Enable camera permission in system settings.',
      'photo_access_denied' => 'Photo library access was denied. Enable photos permission in system settings.',
      'no_available_camera' => 'No camera is available on this device.',
      'invalid_image' => 'The selected file is not a valid image.',
      _ =>
        error.message?.isNotEmpty == true
            ? error.message!
            : 'Unable to select an image. Please try again.',
    };
    return ImageSelectionException(message, code: code);
  }

  final String message;
  final String? code;

  @override
  String toString() => 'ImageSelectionException($code): $message';
}
