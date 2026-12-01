// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_link.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecipeLinkPlatformEnum _$recipeLinkPlatformEnum_youtube =
    const RecipeLinkPlatformEnum._('youtube');
const RecipeLinkPlatformEnum _$recipeLinkPlatformEnum_tiktok =
    const RecipeLinkPlatformEnum._('tiktok');
const RecipeLinkPlatformEnum _$recipeLinkPlatformEnum_instagram =
    const RecipeLinkPlatformEnum._('instagram');
const RecipeLinkPlatformEnum _$recipeLinkPlatformEnum_facebook =
    const RecipeLinkPlatformEnum._('facebook');
const RecipeLinkPlatformEnum _$recipeLinkPlatformEnum_other =
    const RecipeLinkPlatformEnum._('other');

RecipeLinkPlatformEnum _$recipeLinkPlatformEnumValueOf(String name) {
  switch (name) {
    case 'youtube':
      return _$recipeLinkPlatformEnum_youtube;
    case 'tiktok':
      return _$recipeLinkPlatformEnum_tiktok;
    case 'instagram':
      return _$recipeLinkPlatformEnum_instagram;
    case 'facebook':
      return _$recipeLinkPlatformEnum_facebook;
    case 'other':
      return _$recipeLinkPlatformEnum_other;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecipeLinkPlatformEnum> _$recipeLinkPlatformEnumValues =
    BuiltSet<RecipeLinkPlatformEnum>(const <RecipeLinkPlatformEnum>[
  _$recipeLinkPlatformEnum_youtube,
  _$recipeLinkPlatformEnum_tiktok,
  _$recipeLinkPlatformEnum_instagram,
  _$recipeLinkPlatformEnum_facebook,
  _$recipeLinkPlatformEnum_other,
]);

const RecipeLinkKindEnum _$recipeLinkKindEnum_video =
    const RecipeLinkKindEnum._('video');
const RecipeLinkKindEnum _$recipeLinkKindEnum_post =
    const RecipeLinkKindEnum._('post');
const RecipeLinkKindEnum _$recipeLinkKindEnum_link =
    const RecipeLinkKindEnum._('link');

RecipeLinkKindEnum _$recipeLinkKindEnumValueOf(String name) {
  switch (name) {
    case 'video':
      return _$recipeLinkKindEnum_video;
    case 'post':
      return _$recipeLinkKindEnum_post;
    case 'link':
      return _$recipeLinkKindEnum_link;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecipeLinkKindEnum> _$recipeLinkKindEnumValues =
    BuiltSet<RecipeLinkKindEnum>(const <RecipeLinkKindEnum>[
  _$recipeLinkKindEnum_video,
  _$recipeLinkKindEnum_post,
  _$recipeLinkKindEnum_link,
]);

Serializer<RecipeLinkPlatformEnum> _$recipeLinkPlatformEnumSerializer =
    _$RecipeLinkPlatformEnumSerializer();
Serializer<RecipeLinkKindEnum> _$recipeLinkKindEnumSerializer =
    _$RecipeLinkKindEnumSerializer();

class _$RecipeLinkPlatformEnumSerializer
    implements PrimitiveSerializer<RecipeLinkPlatformEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'youtube': 'youtube',
    'tiktok': 'tiktok',
    'instagram': 'instagram',
    'facebook': 'facebook',
    'other': 'other',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'youtube': 'youtube',
    'tiktok': 'tiktok',
    'instagram': 'instagram',
    'facebook': 'facebook',
    'other': 'other',
  };

  @override
  final Iterable<Type> types = const <Type>[RecipeLinkPlatformEnum];
  @override
  final String wireName = 'RecipeLinkPlatformEnum';

  @override
  Object serialize(Serializers serializers, RecipeLinkPlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecipeLinkPlatformEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecipeLinkPlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RecipeLinkKindEnumSerializer
    implements PrimitiveSerializer<RecipeLinkKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'video': 'video',
    'post': 'post',
    'link': 'link',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'video': 'video',
    'post': 'post',
    'link': 'link',
  };

  @override
  final Iterable<Type> types = const <Type>[RecipeLinkKindEnum];
  @override
  final String wireName = 'RecipeLinkKindEnum';

  @override
  Object serialize(Serializers serializers, RecipeLinkKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecipeLinkKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecipeLinkKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RecipeLink extends RecipeLink {
  @override
  final String url;
  @override
  final RecipeLinkPlatformEnum platform;
  @override
  final RecipeLinkKindEnum kind;
  @override
  final String? embedUrl;

  factory _$RecipeLink([void Function(RecipeLinkBuilder)? updates]) =>
      (RecipeLinkBuilder()..update(updates))._build();

  _$RecipeLink._(
      {required this.url,
      required this.platform,
      required this.kind,
      this.embedUrl})
      : super._();
  @override
  RecipeLink rebuild(void Function(RecipeLinkBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecipeLinkBuilder toBuilder() => RecipeLinkBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecipeLink &&
        url == other.url &&
        platform == other.platform &&
        kind == other.kind &&
        embedUrl == other.embedUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, embedUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecipeLink')
          ..add('url', url)
          ..add('platform', platform)
          ..add('kind', kind)
          ..add('embedUrl', embedUrl))
        .toString();
  }
}

class RecipeLinkBuilder implements Builder<RecipeLink, RecipeLinkBuilder> {
  _$RecipeLink? _$v;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  RecipeLinkPlatformEnum? _platform;
  RecipeLinkPlatformEnum? get platform => _$this._platform;
  set platform(RecipeLinkPlatformEnum? platform) => _$this._platform = platform;

  RecipeLinkKindEnum? _kind;
  RecipeLinkKindEnum? get kind => _$this._kind;
  set kind(RecipeLinkKindEnum? kind) => _$this._kind = kind;

  String? _embedUrl;
  String? get embedUrl => _$this._embedUrl;
  set embedUrl(String? embedUrl) => _$this._embedUrl = embedUrl;

  RecipeLinkBuilder() {
    RecipeLink._defaults(this);
  }

  RecipeLinkBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _url = $v.url;
      _platform = $v.platform;
      _kind = $v.kind;
      _embedUrl = $v.embedUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecipeLink other) {
    _$v = other as _$RecipeLink;
  }

  @override
  void update(void Function(RecipeLinkBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecipeLink build() => _build();

  _$RecipeLink _build() {
    final _$result = _$v ??
        _$RecipeLink._(
          url: BuiltValueNullFieldError.checkNotNull(url, r'RecipeLink', 'url'),
          platform: BuiltValueNullFieldError.checkNotNull(
              platform, r'RecipeLink', 'platform'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'RecipeLink', 'kind'),
          embedUrl: embedUrl,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
