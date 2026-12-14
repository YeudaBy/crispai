import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'image_files.dart' show imageKey;

/// Photos from the network, kept on the device so a second look (or the next app start) doesn't
/// download them again. Photo URLs never change content (a new photo gets a new address), so a
/// stored copy is always right; only the size of the folder needs watching.
abstract class NetworkImageCache {
  ImageProvider provider(String url);
}

final networkImageCacheProvider = Provider<NetworkImageCache>((ref) => DiskNetworkImageCache());

/// The photo sizes the API stores for every photo, by their long side in pixels.
const storedImageWidths = {'thumb': 320, 'md': 800, 'lg': 1600};

final _variant = RegExp(r'/(thumb|md|lg)\.webp$');

/// The address of the smallest stored size that is at least [physicalWidth] pixels wide.
/// Addresses that aren't one of the stored sizes come back unchanged.
String sizedImageUrl(String url, double physicalWidth) {
  final uri = Uri.tryParse(url);
  if (uri == null) return url;
  final match = _variant.firstMatch(uri.path);
  if (match == null) return url;
  final name = !physicalWidth.isFinite
      ? 'lg'
      : physicalWidth <= storedImageWidths['thumb']!
      ? 'thumb'
      : physicalWidth <= storedImageWidths['md']!
      ? 'md'
      : 'lg';
  return uri.replace(path: uri.path.replaceRange(match.start, match.end, '/$name.webp')).toString();
}

/// Files in the app's cache folder (the system may clear it when space runs low), trimmed to
/// [maxBytes] by dropping the photos looked at least recently.
class DiskNetworkImageCache implements NetworkImageCache {
  DiskNetworkImageCache({
    Future<Directory> Function()? root,
    Dio? dio,
    this.maxBytes = 150 * 1024 * 1024,
    this.trimTo = 120 * 1024 * 1024,
    @visibleForTesting Stream<FileSystemEntity> Function(Directory dir)? listFiles,
  }) : _root = root ?? getApplicationCacheDirectory,
       _list = listFiles ?? ((dir) => dir.list()),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 30),
               responseType: ResponseType.bytes,
             ),
           );

  final Future<Directory> Function() _root;
  final Stream<FileSystemEntity> Function(Directory dir) _list;
  final Dio _dio;
  final int maxBytes;
  final int trimTo;
  Future<Directory>? _dir;
  int _writesSinceTrim = 0;
  bool _trimming = false;

  /// When each photo was last stored. A trim judges the folder as it was when it started, so it
  /// never counts (or drops) a photo stored while it runs.
  final _storedAt = <String, DateTime>{};

  /// Downloads in progress, so two widgets showing one photo fetch it once.
  final _inFlight = <String, Future<Uint8List>>{};

  @override
  ImageProvider provider(String url) => CachedImage(url, this);

  Future<Directory> _directory() => _dir ??= () async {
    final dir = Directory('${(await _root()).path}/images');
    if (!dir.existsSync()) await dir.create(recursive: true);
    // Trim once per app run too, in case the last run stopped before it could.
    unawaited(_trim(dir));
    return dir;
  }();

  /// The photo's bytes: from the device when stored, otherwise downloaded and stored.
  Future<Uint8List> bytes(String url) async {
    final dir = await _directory();
    final file = File('${dir.path}/${imageKey(url)}');
    if (file.existsSync()) {
      try {
        final data = await file.readAsBytes();
        // Mark it as recently used, so trimming keeps it.
        unawaited(file.setLastModified(DateTime.now()).catchError((_) {}));
        if (data.isNotEmpty) return data;
      } on FileSystemException {
        // Fall through and download it again.
      }
    }
    // The callback must not return the removed future: whenComplete would wait on itself.
    return _inFlight[url] ??= _download(url, file).whenComplete(() {
      _inFlight.remove(url);
    });
  }

  Future<Uint8List> _download(String url, File file) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = Uint8List.fromList(response.data ?? const []);
    if (data.isEmpty) throw StateError('empty image: $url');
    try {
      final part = File('${file.path}.part');
      await part.writeAsBytes(data, flush: true);
      _storedAt[file.path] = DateTime.now();
      await part.rename(file.path);
      if (++_writesSinceTrim >= 25) unawaited(_trim(file.parent));
    } on FileSystemException {
      // A full disk only costs the stored copy; the photo still shows.
    }
    return data;
  }

  Future<void> _trim(Directory dir) async {
    if (_trimming) return;
    _trimming = true;
    _writesSinceTrim = 0;
    final started = DateTime.now();
    bool newer(File file) => !(_storedAt[file.path]?.isBefore(started) ?? true);
    try {
      final files = <(File, int, DateTime)>[];
      var total = 0;
      await for (final entity in _list(dir)) {
        if (entity is! File) continue;
        final stat = await entity.stat();
        if (entity.path.endsWith('.part') &&
            DateTime.now().difference(stat.modified) > const Duration(hours: 1)) {
          await entity.delete().catchError((_) => entity);
          continue;
        }
        if (newer(entity)) continue;
        files.add((entity, stat.size, stat.modified));
        total += stat.size;
      }
      if (total <= maxBytes) return;
      files.sort((a, b) => a.$3.compareTo(b.$3));
      for (final (file, size, _) in files) {
        if (total <= trimTo) break;
        await file.delete().catchError((_) => file);
        total -= size;
      }
    } on FileSystemException {
      // Nothing to do: the next trim tries again.
    } finally {
      _trimming = false;
      _storedAt.removeWhere((_, at) => at.isBefore(started));
    }
  }
}

/// An [ImageProvider] that reads through [DiskNetworkImageCache].
@immutable
class CachedImage extends ImageProvider<CachedImage> {
  const CachedImage(this.url, this.cache);

  final String url;
  final DiskNetworkImageCache cache;

  @override
  Future<CachedImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<CachedImage>(this);

  @override
  ImageStreamCompleter loadImage(CachedImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _load(key, decode),
        scale: 1,
        debugLabel: url,
        informationCollector: () => [DiagnosticsProperty<String>('URL', url)],
      );

  Future<ui.Codec> _load(CachedImage key, ImageDecoderCallback decode) async {
    try {
      final data = await cache.bytes(url);
      return await decode(await ui.ImmutableBuffer.fromUint8List(data));
    } catch (_) {
      // Let a later build try again instead of keeping the failure in memory.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) => other is CachedImage && other.url == url;

  @override
  int get hashCode => url.hashCode;

  @override
  String toString() => 'CachedImage("$url")';
}

/// For tests: the plain network image, with no files.
class PlainNetworkImageCache implements NetworkImageCache {
  const PlainNetworkImageCache();
  @override
  ImageProvider provider(String url) => NetworkImage(url);
}
