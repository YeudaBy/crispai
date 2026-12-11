// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MediaOut extends MediaOut {
  @override
  final String id;
  @override
  final MediaKind kind;
  @override
  final MediaStatus status;
  @override
  final int? width;
  @override
  final int? height;
  @override
  final String? blurhash;
  @override
  final String? altText;
  @override
  final BuiltMap<String, String> urls;
  @override
  final int? durationMs;

  factory _$MediaOut([void Function(MediaOutBuilder)? updates]) =>
      (MediaOutBuilder()..update(updates))._build();

  _$MediaOut._(
      {required this.id,
      required this.kind,
      required this.status,
      this.width,
      this.height,
      this.blurhash,
      this.altText,
      required this.urls,
      this.durationMs})
      : super._();
  @override
  MediaOut rebuild(void Function(MediaOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MediaOutBuilder toBuilder() => MediaOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MediaOut &&
        id == other.id &&
        kind == other.kind &&
        status == other.status &&
        width == other.width &&
        height == other.height &&
        blurhash == other.blurhash &&
        altText == other.altText &&
        urls == other.urls &&
        durationMs == other.durationMs;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, blurhash.hashCode);
    _$hash = $jc(_$hash, altText.hashCode);
    _$hash = $jc(_$hash, urls.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MediaOut')
          ..add('id', id)
          ..add('kind', kind)
          ..add('status', status)
          ..add('width', width)
          ..add('height', height)
          ..add('blurhash', blurhash)
          ..add('altText', altText)
          ..add('urls', urls)
          ..add('durationMs', durationMs))
        .toString();
  }
}

class MediaOutBuilder implements Builder<MediaOut, MediaOutBuilder> {
  _$MediaOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  MediaKind? _kind;
  MediaKind? get kind => _$this._kind;
  set kind(MediaKind? kind) => _$this._kind = kind;

  MediaStatus? _status;
  MediaStatus? get status => _$this._status;
  set status(MediaStatus? status) => _$this._status = status;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  String? _blurhash;
  String? get blurhash => _$this._blurhash;
  set blurhash(String? blurhash) => _$this._blurhash = blurhash;

  String? _altText;
  String? get altText => _$this._altText;
  set altText(String? altText) => _$this._altText = altText;

  MapBuilder<String, String>? _urls;
  MapBuilder<String, String> get urls =>
      _$this._urls ??= MapBuilder<String, String>();
  set urls(MapBuilder<String, String>? urls) => _$this._urls = urls;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  MediaOutBuilder() {
    MediaOut._defaults(this);
  }

  MediaOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _status = $v.status;
      _width = $v.width;
      _height = $v.height;
      _blurhash = $v.blurhash;
      _altText = $v.altText;
      _urls = $v.urls.toBuilder();
      _durationMs = $v.durationMs;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MediaOut other) {
    _$v = other as _$MediaOut;
  }

  @override
  void update(void Function(MediaOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MediaOut build() => _build();

  _$MediaOut _build() {
    _$MediaOut _$result;
    try {
      _$result = _$v ??
          _$MediaOut._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'MediaOut', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'MediaOut', 'kind'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'MediaOut', 'status'),
            width: width,
            height: height,
            blurhash: blurhash,
            altText: altText,
            urls: urls.build(),
            durationMs: durationMs,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'urls';
        urls.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MediaOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
