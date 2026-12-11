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
}

/// A processed photo: its media id, and the address of its large size for a preview.
class UploadedImage {
  const UploadedImage(this.id, {this.url});
  final String id;
  final String? url;
}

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

  static const _types = {
    'image/jpeg': api.UploadRequestContentTypeEnum.imageSlashJpeg,
    'image/png': api.UploadRequestContentTypeEnum.imageSlashPng,
    'image/webp': api.UploadRequestContentTypeEnum.imageSlashWebp,
  };

  @override
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType}) async {
    final type = _types[contentType];
    if (type == null) throw const UploadFailed('unsupported');
    final media = _api.getMediaApi();
    final ticket = (await media.mediaCreateUpload(
      uploadRequest: api.UploadRequest(
        (b) => b
          ..contentType = type
          ..size = bytes.length,
      ),
    )).data!;
    await _storage.put<void>(
      ticket.upload.url,
      data: Stream.fromIterable([bytes]),
      options: Options(
        headers: {...ticket.upload.headers.toMap(), Headers.contentLengthHeader: bytes.length},
      ),
    );
    var out = (await media.mediaCompleteUpload(mediaId: ticket.mediaId)).data!;
    for (var attempt = 0; attempt < 40 && out.status != api.MediaStatus.ready; attempt++) {
      if (out.status == api.MediaStatus.failed || out.status == api.MediaStatus.rejected) {
        throw const UploadFailed('processing failed');
      }
      await Future<void>.delayed(pollEvery);
      out = (await media.mediaGet(mediaId: ticket.mediaId)).data!;
    }
    if (out.status != api.MediaStatus.ready) throw const UploadFailed('processing timed out');
    return UploadedImage(out.id, url: out.urls['lg'] ?? out.urls.values.firstOrNull);
  }
}
