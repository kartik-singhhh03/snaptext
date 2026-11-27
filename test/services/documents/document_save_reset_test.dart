import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';
import 'package:snaptext/services/ocr/ocr_service_provider.dart';

import '../../helpers/fake_document_repository.dart';

class _SeededOcr extends OcrSessionController {
  _SeededOcr(this.seed);
  final OcrSessionState seed;

  @override
  OcrSessionState build() => seed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reset clears bound document id so new scan cannot overwrite History doc',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = FakeDocumentRepository();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          documentRepositoryProvider.overrideWithValue(repo),
          ocrSessionProvider.overrideWith(
            () => _SeededOcr(
              OcrSessionState(
                status: OcrStatus.success,
                results: [
                  OcrResult(
                    id: 'r1',
                    sourceImagePath: '/tmp/a.jpg',
                    fullText: 'Hello',
                    script: OcrScript.latin,
                    processedAt: DateTime.utc(2026, 1, 1),
                    blocks: const [],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final save = container.read(documentSaveProvider.notifier);
      save.bindExistingDocument('history-doc-id');
      expect(
        container.read(documentSaveProvider).savedDocumentId,
        'history-doc-id',
      );

      save.reset();
      expect(container.read(documentSaveProvider).savedDocumentId, isNull);

      final created = await save.saveFromOcrSession(
        title: 'New scan',
        editedText: 'Hello',
      );
      expect(created, isNotNull);
      expect(created!.id, isNot('history-doc-id'));
      expect(repo.documents.containsKey('history-doc-id'), isFalse);
      expect(repo.documents.containsKey(created.id), isTrue);
    },
  );
}