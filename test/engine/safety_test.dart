import 'package:flutter_test/flutter_test.dart';
import 'package:zapdl/engine/file_category.dart';
import 'package:zapdl/engine/file_utils.dart';

void main() {
  group('file names', () {
    test('bidirectional overrides cannot disguise an extension', () {
      expect(sanitizeFileName('invoice\u202Efdp.exe'), 'invoicefdp.exe');
      expect(sanitizeFileName('a\u2066b\u2069c.txt'), 'abc.txt');
    });

    test('the Persian half-space is kept', () {
      expect(sanitizeFileName('می\u200Cخواهم.txt'), 'می\u200Cخواهم.txt');
    });
  });

  group('executable detection', () {
    test('programs and scripts need confirmation', () {
      for (final n in [
        'setup.exe',
        'run.BAT',
        'x.ps1',
        'a.msi',
        'tool.jar',
        'x.lnk',
        'app.apk',
      ]) {
        expect(isExecutableName(n), isTrue, reason: n);
      }
    });

    test('ordinary files do not', () {
      for (final n in [
        'movie.mp4',
        'doc.pdf',
        'photo.jpg',
        'archive.zip',
        'noextension',
      ]) {
        expect(isExecutableName(n), isFalse, reason: n);
      }
    });
  });
}
