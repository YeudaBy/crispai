import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crispai/core/image_cache.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _base = 'https://crispai.example/media/u/a/b';

void main() {
  test('picks the smallest stored size that fills the space', () {
    expect(sizedImageUrl('$_base/lg.webp', 112 * 2), '$_base/thumb.webp');
    expect(sizedImageUrl('$_base/lg.webp', 320), '$_base/thumb.webp');
    expect(sizedImageUrl('$_base/thumb.webp', 390 * 2), '$_base/md.webp');
    expect(sizedImageUrl('$_base/md.webp', 390 * 3), '$_base/lg.webp');
    expect(sizedImageUrl('$_base/md.webp', double.infinity), '$_base/lg.webp');
  });

  test('leaves other addresses alone', () {
    expect(sizedImageUrl('$_base/video.mp4', 100), '$_base/video.mp4');
    expect(sizedImageUrl('https://x.example/a.png', 100), 'https://x.example/a.png');
    expect(sizedImageUrl('$_base/lg.webp?sig=1', 100), '$_base/thumb.webp?sig=1');
  });

  test('downloads a photo once and serves the stored copy after', () async {
    final dir = await Directory.systemTemp.createTemp('images');
    addTearDown(() => dir.delete(recursive: true));
    final http = _Bytes([1, 2, 3]);
    final dio = Dio()..httpClientAdapter = http;

    final first = DiskNetworkImageCache(root: () async => dir, dio: dio);
    expect(await first.bytes('$_base/md.webp'), [1, 2, 3]);
    // Two widgets asking at once share one download.
    await Future.wait([first.bytes('$_base/thumb.webp'), first.bytes('$_base/thumb.webp')]);
    expect(http.calls, 2);

    final nextRun = DiskNetworkImageCache(root: () async => dir, dio: dio);
    expect(await nextRun.bytes('$_base/md.webp'), [1, 2, 3]);
    expect(http.calls, 2);
  });

  test('keeps the folder under its size by dropping the least recently used photos', () async {
    final dir = await Directory.systemTemp.createTemp('images');
    addTearDown(() => dir.delete(recursive: true));
    final images = Directory('${dir.path}/images')..createSync();
    final old = DateTime.now().subtract(const Duration(days: 3));
    for (var i = 0; i < 5; i++) {
      File('${images.path}/old$i')
        ..writeAsBytesSync(List.filled(100, i))
        ..setLastModifiedSync(old.add(Duration(minutes: i)));
    }
    final dio = Dio()..httpClientAdapter = _Bytes(List.filled(100, 9));
    final cache = DiskNetworkImageCache(
      root: () async => dir,
      dio: dio,
      maxBytes: 450,
      trimTo: 300,
    );
    await cache.bytes('$_base/lg.webp');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final left = images.listSync().map((f) => f.uri.pathSegments.last).toSet();
    // 500 bytes is over the 450 limit, so the two oldest go to get under 300; the new photo fits.
    expect(left, containsAll(['old2', 'old3', 'old4']));
    expect(left, isNot(anyOf(contains('old0'), contains('old1'))));
    expect(left.length, 4);
  });

  test('a photo stored while a trim runs is neither counted nor dropped', () async {
    final dir = await Directory.systemTemp.createTemp('images');
    addTearDown(() => dir.delete(recursive: true));
    final images = Directory('${dir.path}/images')..createSync();
    final old = DateTime.now().subtract(const Duration(days: 3));
    for (var i = 0; i < 5; i++) {
      File('${images.path}/old$i')
        ..writeAsBytesSync(List.filled(100, i))
        ..setLastModifiedSync(old.add(Duration(minutes: i)));
    }
    // The trim that starts with the cache pauses after its first file, until the new photo is
    // stored; then it lists the rest, the new photo included.
    final stored = Completer<void>();
    Stream<FileSystemEntity> slowList(Directory d) async* {
      var first = true;
      await for (final entity in d.list()) {
        if (!first) yield entity;
        if (first) {
          first = false;
          await stored.future;
          yield entity;
        }
      }
      // The new photo, in case the folder listing had already passed its name.
      for (final f in d.listSync()) {
        if (!f.uri.pathSegments.last.startsWith('old') && !f.path.endsWith('.part')) yield f;
      }
    }

    final dio = Dio()..httpClientAdapter = _Bytes(List.filled(100, 9));
    final cache = DiskNetworkImageCache(
      root: () async => dir,
      dio: dio,
      maxBytes: 450,
      trimTo: 300,
      listFiles: slowList,
    );
    await cache.bytes('$_base/lg.webp');
    stored.complete();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final left = images.listSync().map((f) => f.uri.pathSegments.last).toSet();
    // Only the 500 old bytes count: the two oldest go, and the new photo stays.
    expect(left, containsAll(['old2', 'old3', 'old4']));
    expect(left, isNot(anyOf(contains('old0'), contains('old1'))));
    expect(left.length, 4);
  });
}

class _Bytes implements HttpClientAdapter {
  _Bytes(this.data);
  final List<int> data;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromBytes(
      data,
      200,
      headers: {
        Headers.contentTypeHeader: ['image/webp'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
