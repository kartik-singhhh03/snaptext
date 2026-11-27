import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:snaptext/services/export/export_filename.dart';

void main() {
  test('sanitize removes invalid characters', () {
    expect(
      ExportFilename.sanitizeBase(r'My Invoice<>:"/\|?*.pdf'),
      'My_Invoice_.pdf',
    );
  });

  test('empty title falls back', () {
    expect(ExportFilename.sanitizeBase('   '), 'SnapText_document');
  });

  test('uniquePath appends index for duplicates', () async {
    final dir = p.join('D:', 'tmp');
    final existing = <String>{};
    final first = await ExportFilename.uniquePath(
      directory: dir,
      title: 'Doc',
      extension: 'txt',
      exists: (path) async => existing.contains(path),
    );
    expect(first, p.join(dir, 'Doc.txt'));

    existing.add(first);
    final second = await ExportFilename.uniquePath(
      directory: dir,
      title: 'Doc',
      extension: 'txt',
      exists: (path) async => existing.contains(path),
    );
    expect(second, p.join(dir, 'Doc_2.txt'));
  });
}