// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MediaRef extends MediaRef {
  @override
  final String mediaId;
  @override
  final String? url;
  @override
  final BuiltMap<String, String>? urls;
  @override
  final String? blurhash;
  @override
  final int? width;
  @override
  final int? height;
  @override
  final String? alt;

  factory _$MediaRef([void Function(MediaRefBuilder)? updates]) =>
      (MediaRefBuilder()..update(updates))._build();

  _$MediaRef._(
      {required this.mediaId,
      this.url,
      this.urls,
      this.blurhash,
      this.width,
      this.height,
      this.alt})
      : super._();
  @override
  MediaRef rebuild(void Function(MediaRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MediaRefBuilder toBuilder() => MediaRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MediaRef &&
        mediaId == other.mediaId &&
        url == other.url &&
        urls == other.urls &&
        blurhash == other.blurhash &&
        width == other.width &&
        height == other.height &&
        alt == other.alt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mediaId.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, urls.hashCode);
    _$hash = $jc(_$hash, blurhash.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, alt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MediaRef')
          ..add('mediaId', mediaId)
          ..add('url', url)
          ..add('urls', urls)
          ..add('blurhash', blurhash)
          ..add('width', width)
          ..add('height', height)
          ..add('alt', alt))
        .toString();
  }
}

class MediaRefBuilder implements Builder<MediaRef, MediaRefBuilder> {
  _$MediaRef? _$v;

  String? _mediaId;
  String? get mediaId => _$this._mediaId;
  set mediaId(String? mediaId) => _$this._mediaId = mediaId;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  MapBuilder<String, String>? _urls;
  MapBuilder<String, String> get urls =>
      _$this._urls ??= MapBuilder<String, String>();
  set urls(MapBuilder<String, String>? urls) => _$this._urls = urls;

  String? _blurhash;
  String? get blurhash => _$this._blurhash;
  set blurhash(String? blurhash) => _$this._blurhash = blurhash;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  String? _alt;
  String? get alt => _$this._alt;
  set alt(String? alt) => _$this._alt = alt;

  MediaRefBuilder() {
    MediaRef._defaults(this);
  }

  MediaRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mediaId = $v.mediaId;
      _url = $v.url;
      _urls = $v.urls?.toBuilder();
      _blurhash = $v.blurhash;
      _width = $v.width;
      _height = $v.height;
      _alt = $v.alt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MediaRef other) {
    _$v = other as _$MediaRef;
  }

  @override
  void update(void Function(MediaRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MediaRef build() => _build();

  _$MediaRef _build() {
    _$MediaRef _$result;
    try {
      _$result = _$v ??
          _$MediaRef._(
            mediaId: BuiltValueNullFieldError.checkNotNull(
                mediaId, r'MediaRef', 'mediaId'),
            url: url,
            urls: _urls?.build(),
            blurhash: blurhash,
            width: width,
            height: height,
            alt: alt,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'urls';
        _urls?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MediaRef', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
