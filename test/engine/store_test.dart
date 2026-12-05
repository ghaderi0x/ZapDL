import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zapdl/engine/models.dart';
import 'package:zapdl/engine/store.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zapdl_store');
    file = File(p.join(dir.path, 'downloads.json'));
  });

  tearDown(() => dir.delete(recursive: true));

  List<String> corruptCopies() => dir
      .listSync()
      .map((e) => p.basename(e.path))
      .where((n) => n.contains('.corrupt-'))
      .toList();

  test('a missing file is an empty list', () async {
    expect(await JsonFileDownloadStore(file).load(), isEmpty);
  });

  test('one damaged record does not cost the whole list', () async {
    final good = DownloadTask(
      id: 'a',
      url: 'http://x/a.bin',
      fileName: 'a.bin',
      directory: '/tmp',
    );
    await file.writeAsString(
      jsonEncode({
        'version': 1,
        'tasks': [
          good.toJson(),
          {'broken': true},
        ],
      }),
    );
    final tasks = await JsonFileDownloadStore(file).load();
    expect(tasks.map((t) => t.id), ['a']);
    expect(
      corruptCopies(),
      hasLength(1),
      reason: 'the original is kept for diagnosis',
    );
    expect(file.existsSync(), isTrue);
  });

  test('an unparsable file is moved aside, not deleted', () async {
    await file.writeAsString('{ this is not json');
    expect(await JsonFileDownloadStore(file).load(), isEmpty);
    expect(file.existsSync(), isFalse);
    expect(corruptCopies(), hasLength(1));
  });

  test('tasks round-trip through save and load', () async {
    final store = JsonFileDownloadStore(file);
    final t = DownloadTask(
      id: 'z',
      url: 'http://x/z.bin',
      fileName: 'z.bin',
      directory: '/tmp',
    );
    await store.save([t]);
    final back = await store.load();
    expect(back.single.id, 'z');
    expect(back.single.url, 'http://x/z.bin');
  });
}
