import 'dart:convert';
import 'dart:io';

import 'models.dart';

abstract class DownloadStore {
  Future<List<DownloadTask>> load();
  Future<void> save(List<DownloadTask> tasks);
}

/// Persists download records as versioned JSON with atomic replace
/// (write temp file, then rename) so a crash never leaves a half-written file.
///
/// The [DownloadStore] interface lets this be swapped for a SQLite/Drift
/// implementation later without touching the engine.
class JsonFileDownloadStore implements DownloadStore {
  JsonFileDownloadStore(this.file);

  final File file;
  static const _version = 1;

  @override
  Future<List<DownloadTask>> load() async {
    if (!await file.exists()) return [];
    // An I/O failure (file briefly locked by a scanner, for example) is NOT a
    // corrupt file. It is rethrown so the next save can never overwrite the
    // history with an empty list.
    final text = await file.readAsString();
    List<dynamic>? list;
    try {
      final decoded = jsonDecode(text);
      list = (decoded as Map<String, dynamic>)['tasks'] as List<dynamic>;
    } on FormatException {
      list = null;
    } on TypeError {
      list = null;
    }
    if (list == null) {
      await _quarantine();
      return [];
    }
    final out = <DownloadTask>[];
    var skipped = 0;
    for (final item in list) {
      try {
        out.add(DownloadTask.fromJson((item as Map).cast<String, dynamic>()));
      } catch (_) {
        skipped++; // one damaged record must not cost the whole list
      }
    }
    if (skipped > 0) await _quarantine(copyOnly: true);
    return out;
  }

  /// Keeps the unreadable file next to the store, with a timestamp so an
  /// earlier copy is never overwritten.
  Future<void> _quarantine({bool copyOnly = false}) async {
    final target =
        '${file.path}.corrupt-${DateTime.now().millisecondsSinceEpoch}';
    try {
      if (copyOnly) {
        await file.copy(target);
      } else {
        await file.rename(target);
      }
    } catch (_) {}
  }

  @override
  Future<void> save(List<DownloadTask> tasks) {
    // Serialize writes: concurrent saves would share the temp file and the
    // second rename would fail.
    final json = jsonEncode({
      'version': _version,
      'tasks': tasks.map((t) => t.toJson()).toList(),
    });
    final next = _lastSave.catchError((Object _) {}).then((_) async {
      await file.parent.create(recursive: true);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(json, flush: true);
      await tmp.rename(file.path);
    });
    _lastSave = next;
    return next;
  }

  Future<void> _lastSave = Future<void>.value();
}

class InMemoryDownloadStore implements DownloadStore {
  List<DownloadTask> saved = [];

  @override
  Future<List<DownloadTask>> load() async =>
      saved.map((t) => t.copy()).toList();

  @override
  Future<void> save(List<DownloadTask> tasks) async {
    saved = tasks.map((t) => t.copy()).toList();
  }
}
