// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_ticket.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UploadTicket extends UploadTicket {
  @override
  final String mediaId;
  @override
  final UploadInstructions upload;

  factory _$UploadTicket([void Function(UploadTicketBuilder)? updates]) =>
      (UploadTicketBuilder()..update(updates))._build();

  _$UploadTicket._({required this.mediaId, required this.upload}) : super._();
  @override
  UploadTicket rebuild(void Function(UploadTicketBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadTicketBuilder toBuilder() => UploadTicketBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadTicket &&
        mediaId == other.mediaId &&
        upload == other.upload;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mediaId.hashCode);
    _$hash = $jc(_$hash, upload.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadTicket')
          ..add('mediaId', mediaId)
          ..add('upload', upload))
        .toString();
  }
}

class UploadTicketBuilder
    implements Builder<UploadTicket, UploadTicketBuilder> {
  _$UploadTicket? _$v;

  String? _mediaId;
  String? get mediaId => _$this._mediaId;
  set mediaId(String? mediaId) => _$this._mediaId = mediaId;

  UploadInstructionsBuilder? _upload;
  UploadInstructionsBuilder get upload =>
      _$this._upload ??= UploadInstructionsBuilder();
  set upload(UploadInstructionsBuilder? upload) => _$this._upload = upload;

  UploadTicketBuilder() {
    UploadTicket._defaults(this);
  }

  UploadTicketBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mediaId = $v.mediaId;
      _upload = $v.upload.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadTicket other) {
    _$v = other as _$UploadTicket;
  }

  @override
  void update(void Function(UploadTicketBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadTicket build() => _build();

  _$UploadTicket _build() {
    _$UploadTicket _$result;
    try {
      _$result = _$v ??
          _$UploadTicket._(
            mediaId: BuiltValueNullFieldError.checkNotNull(
                mediaId, r'UploadTicket', 'mediaId'),
            upload: upload.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'upload';
        upload.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UploadTicket', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
