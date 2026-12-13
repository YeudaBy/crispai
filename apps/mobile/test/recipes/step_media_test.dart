import 'package:built_collection/built_collection.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/recipes/step_media.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a video step keeps its clip, poster and length, and survives the offline copy', () {
    final ref = api.MediaRef(
      (b) => b
        ..mediaId = 'm1'
        ..kind = api.MediaKind.video
        ..url = 'https://cdn.example/lg.webp'
        ..urls = MapBuilder<String, String>({
          'md': 'https://cdn.example/md.webp',
          'lg': 'https://cdn.example/lg.webp',
        })
        ..videoUrl = 'https://cdn.example/video.mp4'
        ..durationMs = 61000
        ..width = 720
        ..height = 1280,
    );
    final media = stepMediaFrom(ref)!;
    expect(media.isVideo, isTrue);
    expect(media.imageUrl, 'https://cdn.example/md.webp');
    expect(media.videoUrl, 'https://cdn.example/video.mp4');
    expect(media.aspectRatio, closeTo(0.5625, 0.0001));

    final copy = StepMedia.fromJson(media.toJson())!;
    expect(copy.videoUrl, media.videoUrl);
    expect(copy.durationMs, 61000);
    expect(clipLength(copy.durationMs!), '1:01');
  });

  test('a photo has no clip, and a video still being prepared is left out', () {
    final photo = stepMediaFrom(
      api.MediaRef(
        (b) => b
          ..mediaId = 'm2'
          ..kind = api.MediaKind.image
          ..url = 'https://cdn.example/photo.webp',
      ),
    )!;
    expect(photo.isVideo, isFalse);
    expect(photo.imageUrl, 'https://cdn.example/photo.webp');

    final pending = stepMediaFrom(
      api.MediaRef(
        (b) => b
          ..mediaId = 'm3'
          ..kind = api.MediaKind.video
          ..url = 'https://cdn.example/poster.webp',
      ),
    );
    expect(pending, isNull);
    expect(stepMediaFrom(null), isNull);
  });
}
