// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UploadRequestContentTypeEnum
    _$uploadRequestContentTypeEnum_imageSlashJpeg =
    const UploadRequestContentTypeEnum._('imageSlashJpeg');
const UploadRequestContentTypeEnum
    _$uploadRequestContentTypeEnum_imageSlashPng =
    const UploadRequestContentTypeEnum._('imageSlashPng');
const UploadRequestContentTypeEnum
    _$uploadRequestContentTypeEnum_imageSlashWebp =
    const UploadRequestContentTypeEnum._('imageSlashWebp');
const UploadRequestContentTypeEnum
    _$uploadRequestContentTypeEnum_videoSlashMp4 =
    const UploadRequestContentTypeEnum._('videoSlashMp4');
const UploadRequestContentTypeEnum
    _$uploadRequestContentTypeEnum_videoSlashQuicktime =
    const UploadRequestContentTypeEnum._('videoSlashQuicktime');
const UploadRequestContentTypeEnum
    _$uploadRequestContentTypeEnum_videoSlashWebm =
    const UploadRequestContentTypeEnum._('videoSlashWebm');

UploadRequestContentTypeEnum _$uploadRequestContentTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'imageSlashJpeg':
      return _$uploadRequestContentTypeEnum_imageSlashJpeg;
    case 'imageSlashPng':
      return _$uploadRequestContentTypeEnum_imageSlashPng;
    case 'imageSlashWebp':
      return _$uploadRequestContentTypeEnum_imageSlashWebp;
    case 'videoSlashMp4':
      return _$uploadRequestContentTypeEnum_videoSlashMp4;
    case 'videoSlashQuicktime':
      return _$uploadRequestContentTypeEnum_videoSlashQuicktime;
    case 'videoSlashWebm':
      return _$uploadRequestContentTypeEnum_videoSlashWebm;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UploadRequestContentTypeEnum>
    _$uploadRequestContentTypeEnumValues =
    BuiltSet<UploadRequestContentTypeEnum>(const <UploadRequestContentTypeEnum>[
  _$uploadRequestContentTypeEnum_imageSlashJpeg,
  _$uploadRequestContentTypeEnum_imageSlashPng,
  _$uploadRequestContentTypeEnum_imageSlashWebp,
  _$uploadRequestContentTypeEnum_videoSlashMp4,
  _$uploadRequestContentTypeEnum_videoSlashQuicktime,
  _$uploadRequestContentTypeEnum_videoSlashWebm,
]);

Serializer<UploadRequestContentTypeEnum>
    _$uploadRequestContentTypeEnumSerializer =
    _$UploadRequestContentTypeEnumSerializer();

class _$UploadRequestContentTypeEnumSerializer
    implements PrimitiveSerializer<UploadRequestContentTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'imageSlashJpeg': 'image/jpeg',
    'imageSlashPng': 'image/png',
    'imageSlashWebp': 'image/webp',
    'videoSlashMp4': 'video/mp4',
    'videoSlashQuicktime': 'video/quicktime',
    'videoSlashWebm': 'video/webm',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image/jpeg': 'imageSlashJpeg',
    'image/png': 'imageSlashPng',
    'image/webp': 'imageSlashWebp',
    'video/mp4': 'videoSlashMp4',
    'video/quicktime': 'videoSlashQuicktime',
    'video/webm': 'videoSlashWebm',
  };

  @override
  final Iterable<Type> types = const <Type>[UploadRequestContentTypeEnum];
  @override
  final String wireName = 'UploadRequestContentTypeEnum';

  @override
  Object serialize(Serializers serializers, UploadRequestContentTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UploadRequestContentTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UploadRequestContentTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UploadRequest extends UploadRequest {
  @override
  final UploadRequestContentTypeEnum contentType;
  @override
  final int size;
  @override
  final String? altText;

  factory _$UploadRequest([void Function(UploadRequestBuilder)? updates]) =>
      (UploadRequestBuilder()..update(updates))._build();

  _$UploadRequest._(
      {required this.contentType, required this.size, this.altText})
      : super._();
  @override
  UploadRequest rebuild(void Function(UploadRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadRequestBuilder toBuilder() => UploadRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadRequest &&
        contentType == other.contentType &&
        size == other.size &&
        altText == other.altText;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, contentType.hashCode);
    _$hash = $jc(_$hash, size.hashCode);
    _$hash = $jc(_$hash, altText.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadRequest')
          ..add('contentType', contentType)
          ..add('size', size)
          ..add('altText', altText))
        .toString();
  }
}

class UploadRequestBuilder
    implements Builder<UploadRequest, UploadRequestBuilder> {
  _$UploadRequest? _$v;

  UploadRequestContentTypeEnum? _contentType;
  UploadRequestContentTypeEnum? get contentType => _$this._contentType;
  set contentType(UploadRequestContentTypeEnum? contentType) =>
      _$this._contentType = contentType;

  int? _size;
  int? get size => _$this._size;
  set size(int? size) => _$this._size = size;

  String? _altText;
  String? get altText => _$this._altText;
  set altText(String? altText) => _$this._altText = altText;

  UploadRequestBuilder() {
    UploadRequest._defaults(this);
  }

  UploadRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _contentType = $v.contentType;
      _size = $v.size;
      _altText = $v.altText;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadRequest other) {
    _$v = other as _$UploadRequest;
  }

  @override
  void update(void Function(UploadRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadRequest build() => _build();

  _$UploadRequest _build() {
    final _$result = _$v ??
        _$UploadRequest._(
          contentType: BuiltValueNullFieldError.checkNotNull(
              contentType, r'UploadRequest', 'contentType'),
          size: BuiltValueNullFieldError.checkNotNull(
              size, r'UploadRequest', 'size'),
          altText: altText,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
