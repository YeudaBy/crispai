// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_instructions.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UploadInstructionsMethodEnum _$uploadInstructionsMethodEnum_PUT =
    const UploadInstructionsMethodEnum._('PUT');

UploadInstructionsMethodEnum _$uploadInstructionsMethodEnumValueOf(
    String name) {
  switch (name) {
    case 'PUT':
      return _$uploadInstructionsMethodEnum_PUT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UploadInstructionsMethodEnum>
    _$uploadInstructionsMethodEnumValues =
    BuiltSet<UploadInstructionsMethodEnum>(const <UploadInstructionsMethodEnum>[
  _$uploadInstructionsMethodEnum_PUT,
]);

Serializer<UploadInstructionsMethodEnum>
    _$uploadInstructionsMethodEnumSerializer =
    _$UploadInstructionsMethodEnumSerializer();

class _$UploadInstructionsMethodEnumSerializer
    implements PrimitiveSerializer<UploadInstructionsMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PUT': 'PUT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PUT': 'PUT',
  };

  @override
  final Iterable<Type> types = const <Type>[UploadInstructionsMethodEnum];
  @override
  final String wireName = 'UploadInstructionsMethodEnum';

  @override
  Object serialize(Serializers serializers, UploadInstructionsMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UploadInstructionsMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UploadInstructionsMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UploadInstructions extends UploadInstructions {
  @override
  final UploadInstructionsMethodEnum method;
  @override
  final String url;
  @override
  final BuiltMap<String, String> headers;
  @override
  final DateTime expiresAt;

  factory _$UploadInstructions(
          [void Function(UploadInstructionsBuilder)? updates]) =>
      (UploadInstructionsBuilder()..update(updates))._build();

  _$UploadInstructions._(
      {required this.method,
      required this.url,
      required this.headers,
      required this.expiresAt})
      : super._();
  @override
  UploadInstructions rebuild(
          void Function(UploadInstructionsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadInstructionsBuilder toBuilder() =>
      UploadInstructionsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadInstructions &&
        method == other.method &&
        url == other.url &&
        headers == other.headers &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, headers.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UploadInstructions')
          ..add('method', method)
          ..add('url', url)
          ..add('headers', headers)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class UploadInstructionsBuilder
    implements Builder<UploadInstructions, UploadInstructionsBuilder> {
  _$UploadInstructions? _$v;

  UploadInstructionsMethodEnum? _method;
  UploadInstructionsMethodEnum? get method => _$this._method;
  set method(UploadInstructionsMethodEnum? method) => _$this._method = method;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  MapBuilder<String, String>? _headers;
  MapBuilder<String, String> get headers =>
      _$this._headers ??= MapBuilder<String, String>();
  set headers(MapBuilder<String, String>? headers) => _$this._headers = headers;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  UploadInstructionsBuilder() {
    UploadInstructions._defaults(this);
  }

  UploadInstructionsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _method = $v.method;
      _url = $v.url;
      _headers = $v.headers.toBuilder();
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UploadInstructions other) {
    _$v = other as _$UploadInstructions;
  }

  @override
  void update(void Function(UploadInstructionsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadInstructions build() => _build();

  _$UploadInstructions _build() {
    _$UploadInstructions _$result;
    try {
      _$result = _$v ??
          _$UploadInstructions._(
            method: BuiltValueNullFieldError.checkNotNull(
                method, r'UploadInstructions', 'method'),
            url: BuiltValueNullFieldError.checkNotNull(
                url, r'UploadInstructions', 'url'),
            headers: headers.build(),
            expiresAt: BuiltValueNullFieldError.checkNotNull(
                expiresAt, r'UploadInstructions', 'expiresAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'headers';
        headers.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UploadInstructions', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
