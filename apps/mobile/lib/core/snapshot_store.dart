import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// The last answer to a few requests, kept on the device as JSON so a screen can show it at
/// once on the next app start while the fresh answer loads. It is only a head start: callers
/// always fetch again, and a missing or unreadable copy just means "nothing yet".
abstract class SnapshotStore {
  /// The stored value, or null when there is none or it is older than [maxAge].
  Future<Object?> read(String name, {required Duration maxAge});
  Future<void> write(String name, Object? value);
}

final snapshotStoreProvider = Provider<SnapshotStore>((ref) => DiskSnapshotStore());

/// JSON files in the app's cache folder, which the system may clear when space runs low.
class DiskSnapshotStore implements SnapshotStore {
  DiskSnapshotStore({Future<Directory> Function()? root})
    : _root = root ?? getApplicationCacheDirectory;

  final Future<Directory> Function() _root;
  Future<Directory>? _dir;

  Future<File> _file(String name) async {
    final dir = await (_dir ??= () async {
      final dir = Directory('${(await _root()).path}/snapshots');
      if (!dir.existsSync()) await dir.create(recursive: true);
      return dir;
    }());
    final safe = name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return File('${dir.path}/$safe.json');
  }

  @override
  Future<Object?> read(String name, {required Duration maxAge}) async {
    try {
      final file = await _file(name);
      if (!file.existsSync()) return null;
      if (DateTime.now().difference(file.lastModifiedSync()) > maxAge) return null;
      return jsonDecode(await file.readAsString());
    } catch (_) {
      // Any problem (no folder, a half-written or old-format file) means no head start.
      return null;
    }
  }

  @override
  Future<void> write(String name, Object? value) async {
    try {
      final file = await _file(name);
      final part = File('${file.path}.part');
      await part.writeAsString(jsonEncode(value), flush: true);
      await part.rename(file.path);
    } catch (_) {
      // Losing the head start is harmless.
    }
  }
}

/// For tests and previews.
class MemorySnapshotStore implements SnapshotStore {
  final values = <String, Object?>{};

  @override
  Future<Object?> read(String name, {required Duration maxAge}) async => values[name];

  @override
  Future<void> write(String name, Object? value) async => values[name] = value;
}
