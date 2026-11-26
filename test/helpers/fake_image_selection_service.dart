import 'package:image_picker/image_picker.dart';
import 'package:snaptext/services/image/image_selection_service.dart';

/// Deterministic ImageSelectionService for widget/unit tests.
class FakeImageSelectionService extends ImageSelectionService {
  FakeImageSelectionService({
    this.captureResult,
    this.singleResult,
    this.multipleResult,
    LostDataResponse? lostData,
    this.throwOnCapture = false,
  }) : lostData = lostData ?? LostDataResponse.empty();

  ImagePickResult? captureResult;
  ImagePickResult? singleResult;
  ImagePickResult? multipleResult;
  LostDataResponse lostData;
  bool throwOnCapture;

  int captureCalls = 0;
  int singleCalls = 0;
  int multipleCalls = 0;
  int lostDataCalls = 0;

  @override
  Future<XFile?> captureImage() async {
    captureCalls++;
    if (throwOnCapture) {
      throw ImageSelectionException(
        'No camera is available on this device.',
        code: 'no_available_camera',
      );
    }
    final result = captureResult ?? const ImagePickCancelled();
    return switch (result) {
      ImagePickSingle(:final file) => file,
      ImagePickMultiple(:final files) => files.isEmpty ? null : files.first,
      _ => null,
    };
  }

  @override
  Future<XFile?> pickSingleImage() async {
    singleCalls++;
    final result = singleResult ?? const ImagePickCancelled();
    return switch (result) {
      ImagePickSingle(:final file) => file,
      ImagePickMultiple(:final files) => files.isEmpty ? null : files.first,
      _ => null,
    };
  }

  @override
  Future<List<XFile>> pickMultipleImages() async {
    multipleCalls++;
    final result = multipleResult ?? const ImagePickCancelled();
    return switch (result) {
      ImagePickMultiple(:final files) => files,
      ImagePickSingle(:final file) => [file],
      _ => const [],
    };
  }

  @override
  Future<LostDataResponse> retrieveLostData() async {
    lostDataCalls++;
    return lostData;
  }

  @override
  Future<ImagePickResult> captureImageResult() async {
    captureCalls++;
    if (throwOnCapture) {
      return const ImagePickFailure(
        'No camera is available on this device.',
        code: 'no_available_camera',
      );
    }
    return captureResult ?? const ImagePickCancelled();
  }

  @override
  Future<ImagePickResult> pickSingleImageResult() async {
    singleCalls++;
    return singleResult ?? const ImagePickCancelled();
  }

  @override
  Future<ImagePickResult> pickMultipleImagesResult() async {
    multipleCalls++;
    return multipleResult ?? const ImagePickCancelled();
  }
}
