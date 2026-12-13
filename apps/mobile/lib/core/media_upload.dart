import 'dart:typed_data';

import 'package:crispai_api/crispai_api.dart' as api;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';

/// Uploads an image the way the website does: ask the API for an upload ticket, put the bytes
/// where it says, then wait until the server has processed the photo (resized, metadata
/// stripped).
abstract class MediaUploader {
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType});

  /// A photo or a short video for a recipe step, read from [bytes] (of [size] bytes). Videos take
  /// longer: the server re-encodes them and makes a poster frame.
  Future<UploadedMedia> uploadStepMedia(
    Stream<List<int>> bytes, {
    required int size,
    required String contentType,
  });
}

/// A processed photo: its media id, and the address of its large size for a preview.
class UploadedImage {
  const UploadedImage(this.id, {this.url});
  final String id;
  final String? url;
}

/// A processed step photo or video: what the editor needs to show it before the recipe is saved.
class UploadedMedia {
  const UploadedMedia({required this.id, required this.isVideo, this.posterUrl, this.durationMs});
  final String id;
  final bool isVideo;
  final String? posterUrl;
  final int? durationMs;
}

/// What a step can hold, as the API limits it.
const stepVideoTypes = {'video/mp4', 'video/quicktime', 'video/webm'};
const maxStepVideoBytes = 100 * 1024 * 1024;
const maxStepVideoSeconds = 60;

class UploadFailed implements Exception {
  const UploadFailed(this.reason);
  final String reason;

  @override
  String toString() => 'UploadFailed($reason)';
}

final mediaUploaderProvider = Provider<MediaUploader>(
  (ref) => ApiMediaUploader(ref.watch(apiProvider)),
);

class ApiMediaUploader implements MediaUploader {
  ApiMediaUploader(this._api, {Dio? storage, this.pollEvery = const Duration(milliseconds: 750)})
    : _storage = storage ?? Dio(BaseOptions(sendTimeout: const Duration(seconds: 60)));

  final api.CrispaiApi _api;

  /// A plain client for the storage upload, so the API's sign-in token never goes there.
  final Dio _storage;
  final Duration pollEvery;

  static const _images = {
    'image/jpeg': api.UploadRequestContentTypeEnum.imageSlashJpeg,
    'image/png': api.UploadRequestContentTypeEnum.imageSlashPng,
    'image/webp': api.UploadRequestContentTypeEnum.imageSlashWebp,
  };
  static const _videos = {
    'video/mp4': api.UploadRequestContentTypeEnum.videoSlashMp4,
    'video/quicktime': api.UploadRequestContentTypeEnum.videoSlashQuicktime,
    'video/webm': api.UploadRequestContentTypeEnum.videoSlashWebm,
  };

  @override
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType}) async {
    final type = _images[contentType];
    if (type == null) throw const UploadFailed('unsupported');
    final out = await _upload(Stream.fromIterable([bytes]), bytes.length, type, attempts: 40);
    return UploadedImage(out.id, url: out.urls['lg'] ?? out.urls.values.firstOrNull);
  }

  @override
  Future<UploadedMedia> uploadStepMedia(
    Stream<List<int>> bytes, {
    required int size,
    required String contentType,
  }) async {
    final video = _videos[contentType];
    final type = video ?? _images[contentType];
    if (type == null) throw const UploadFailed('unsupported');
    if (video != null && size > maxStepVideoBytes) throw const UploadFailed('too big');
    // A minute of video takes the server up to about a minute to prepare.
    final out = await _upload(bytes, size, type, attempts: video == null ? 40 : 240);
    return UploadedMedia(
      id: out.id,
      isVideo: out.kind == api.MediaKind.video,
      posterUrl: out.urls['thumb'] ?? out.urls['md'] ?? out.urls['lg'],
      durationMs: out.durationMs,
    );
  }

  Future<api.MediaOut> _upload(
    Stream<List<int>> bytes,
    int size,
    api.UploadRequestContentTypeEnum type, {
    required int attempts,
  }) async {
    final media = _api.getMediaApi();
    final ticket = (await media.mediaCreateUpload(
      uploadRequest: api.UploadRequest(
        (b) => b
          ..contentType = type
          ..size = size,
      ),
    )).data!;
    await _storage.put<void>(
      ticket.upload.url,
      data: bytes,
      options: Options(
        headers: {...ticket.upload.headers.toMap(), Headers.contentLengthHeader: size},
      ),
    );
    var out = (await media.mediaCompleteUpload(mediaId: ticket.mediaId)).data!;
    for (var attempt = 0; attempt < attempts && out.status != api.MediaStatus.ready; attempt++) {
      if (out.status == api.MediaStatus.failed || out.status == api.MediaStatus.rejected) {
        throw UploadFailed(
          out.status == api.MediaStatus.rejected ? 'rejected' : 'processing failed',
        );
      }
      await Future<void>.delayed(pollEvery);
      out = (await media.mediaGet(mediaId: ticket.mediaId)).data!;
    }
    if (out.status != api.MediaStatus.ready) throw const UploadFailed('processing timed out');
    return out;
  }
}
