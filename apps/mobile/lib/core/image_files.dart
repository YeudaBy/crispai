import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'image_cache.dart';

/// Image files kept on the device for the offline library (recipe covers).
///
/// Files are named by a hash of the URL without its query string, so presigned URLs that differ
/// only in their signature map to the same file.
abstract class ImageFiles {
  /// Loads the list of stored files. Until it finishes, [localFile] finds nothing.
  Future<void> init();

  /// The stored file for [url], if there is one.
  File? localFile(String url);
  Future<void> download(String url);
  Future<void> remove(String url);
}

final imageFilesProvider = Provider<ImageFiles>((ref) => DiskImageFiles());

/// Stable 64-bit FNV-1a hash of the URL's path, as 16 hex digits.
String imageKey(String url) {
  final uri = Uri.tryParse(url);
  final key = uri == null ? url : uri.replace(query: '', fragment: '').toString();
  var hash = 0xcbf29ce484222325;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash *= 0x100000001b3; // wraps at 64 bits on the Dart VM
  }
  // Dart ints are signed: print the two 32-bit halves so the name never has a minus sign.
  String half(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  return half(hash >> 32) + half(hash);
}

class DiskImageFiles implements ImageFiles {
  DiskImageFiles({Future<Directory> Function()? root, Dio? dio})
    : _root = root ?? getApplicationSupportDirectory,
      _dio = dio ?? Dio(BaseOptions(receiveTimeout: const Duration(seconds: 30)));

  final Future<Directory> Function() _root;
  final Dio _dio;
  Directory? _dir;
  final _known = <String>{};

  Future<Directory> _directory() async {
    final dir = _dir ??= Directory('${(await _root()).path}/offline-images');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  @override
  Future<void> init() async {
    final dir = await _directory();
    _known
      ..clear()
      ..addAll(
        dir
            .listSync()
            .whereType<File>()
            .map((f) => f.uri.pathSegments.last)
            .where((n) => !n.endsWith('.part')),
      );
  }

  @override
  File? localFile(String url) {
    final dir = _dir;
    final name = imageKey(url);
    if (dir == null || !_known.contains(name)) return null;
    return File('${dir.path}/$name');
  }

  @override
  Future<void> download(String url) async {
    final dir = await _directory();
    final name = imageKey(url);
    if (_known.contains(name)) return;
    final part = '${dir.path}/$name.part';
    await _dio.download(url, part);
    await File(part).rename('${dir.path}/$name');
    _known.add(name);
  }

  @override
  Future<void> remove(String url) async {
    final file = localFile(url);
    _known.remove(imageKey(url));
    if (file != null && file.existsSync()) await file.delete();
  }
}

/// A recipe image: the copy on the device when there is one, otherwise the network. From the
/// network it loads the stored size that fills the space (a small tile never downloads the
/// 1600px photo) and keeps it on the device for next time.
class RecipeImage extends ConsumerWidget {
  const RecipeImage(this.url, {super.key, this.semanticLabel, this.fit = BoxFit.cover});

  final String url;
  final String? semanticLabel;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget fallback(BuildContext _, Object _, StackTrace? _) => const SizedBox.shrink();
    // A photo in the user's own book on this device.
    if (url.startsWith('file://')) {
      return Image.file(
        File.fromUri(Uri.parse(url)),
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: fallback,
      );
    }
    final file = ref.watch(imageFilesProvider).localFile(url);
    if (file != null) {
      return Image.file(file, fit: fit, semanticLabel: semanticLabel, errorBuilder: fallback);
    }
    final cache = ref.watch(networkImageCacheProvider);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // A cover crop fills the box, so the photo must be as wide as the box's longer side.
        final side = [constraints.maxWidth, constraints.maxHeight].where((v) => v.isFinite);
        final width = side.isEmpty ? double.infinity : side.reduce((a, b) => a > b ? a : b);
        return Image(
          image: cache.provider(sizedImageUrl(url, width * ratio)),
          fit: fit,
          semanticLabel: semanticLabel,
          errorBuilder: fallback,
        );
      },
    );
  }
}
