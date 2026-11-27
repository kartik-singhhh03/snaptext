import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'document_export_service.dart';
import 'document_share_service.dart';
import 'export_models.dart';
import 'pdf_export_service.dart';
import 'scanned_pdf_export_service.dart';
import 'searchable_pdf_export_service.dart';
import 'txt_export_service.dart';

final txtExportServiceProvider = Provider<TxtExportService>((ref) {
  return TxtExportService();
});

final pdfExportServiceProvider = Provider<PdfExportService>((ref) {
  return PdfExportService();
});

final scannedPdfExportServiceProvider = Provider<ScannedPdfExportService>((ref) {
  return ScannedPdfExportService();
});

final searchablePdfExportServiceProvider =
    Provider<SearchablePdfExportService>((ref) {
  return SearchablePdfExportService();
});

final documentShareServiceProvider = Provider<DocumentShareService>((ref) {
  return DocumentShareService();
});

final documentExportServiceProvider = Provider<DocumentExportService>((ref) {
  return DocumentExportService(
    txtExportService: ref.watch(txtExportServiceProvider),
    pdfExportService: ref.watch(pdfExportServiceProvider),
    scannedPdfExportService: ref.watch(scannedPdfExportServiceProvider),
    searchablePdfExportService: ref.watch(searchablePdfExportServiceProvider),
    shareService: ref.watch(documentShareServiceProvider),
  );
});

enum ExportUiStatus { idle, exporting, success, error }

class ExportUiState {
  const ExportUiState({
    this.status = ExportUiStatus.idle,
    this.message,
    this.lastFile,
  });

  final ExportUiStatus status;
  final String? message;
  final ExportedFile? lastFile;

  bool get isExporting => status == ExportUiStatus.exporting;

  ExportUiState copyWith({
    ExportUiStatus? status,
    String? message,
    bool clearMessage = false,
    ExportedFile? lastFile,
  }) {
    return ExportUiState(
      status: status ?? this.status,
      message: clearMessage ? null : (message ?? this.message),
      lastFile: lastFile ?? this.lastFile,
    );
  }
}

final exportUiProvider = NotifierProvider<ExportUiController, ExportUiState>(
  ExportUiController.new,
);

class ExportUiController extends Notifier<ExportUiState> {
  @override
  ExportUiState build() => const ExportUiState();

  DocumentExportService get _export => ref.read(documentExportServiceProvider);

  Future<ExportedFile?> exportAndShare({
    required ExportContent content,
    required ExportFormat format,
  }) async {
    if (state.isExporting) return null;
    state = state.copyWith(
      status: ExportUiStatus.exporting,
      clearMessage: true,
    );
    try {
      final file = await _export.exportAndShare(
        content: content,
        format: format,
      );
      state = state.copyWith(
        status: ExportUiStatus.success,
        message: switch (format) {
          ExportFormat.txt => 'Text file ready to share',
          ExportFormat.textPdf => 'Text PDF ready to share',
          ExportFormat.scannedPdf => 'Scanned PDF ready to share',
          ExportFormat.searchablePdf => 'Searchable PDF ready to share',
        },
        lastFile: file,
      );
      return file;
    } on ExportException catch (error) {
      state = state.copyWith(
        status: ExportUiStatus.error,
        message: error.message,
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        status: ExportUiStatus.error,
        message: 'Export failed. Please try again.',
      );
      return null;
    }
  }

  void reset() {
    state = const ExportUiState();
  }
}