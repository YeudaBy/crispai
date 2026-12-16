// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allergen_info.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AllergenInfoKindEnum _$allergenInfoKindEnum_allergen =
    const AllergenInfoKindEnum._('allergen');
const AllergenInfoKindEnum _$allergenInfoKindEnum_sensitivity =
    const AllergenInfoKindEnum._('sensitivity');

AllergenInfoKindEnum _$allergenInfoKindEnumValueOf(String name) {
  switch (name) {
    case 'allergen':
      return _$allergenInfoKindEnum_allergen;
    case 'sensitivity':
      return _$allergenInfoKindEnum_sensitivity;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AllergenInfoKindEnum> _$allergenInfoKindEnumValues =
    BuiltSet<AllergenInfoKindEnum>(const <AllergenInfoKindEnum>[
  _$allergenInfoKindEnum_allergen,
  _$allergenInfoKindEnum_sensitivity,
]);

Serializer<AllergenInfoKindEnum> _$allergenInfoKindEnumSerializer =
    _$AllergenInfoKindEnumSerializer();

class _$AllergenInfoKindEnumSerializer
    implements PrimitiveSerializer<AllergenInfoKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'allergen': 'allergen',
    'sensitivity': 'sensitivity',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'allergen': 'allergen',
    'sensitivity': 'sensitivity',
  };

  @override
  final Iterable<Type> types = const <Type>[AllergenInfoKindEnum];
  @override
  final String wireName = 'AllergenInfoKindEnum';

  @override
  Object serialize(Serializers serializers, AllergenInfoKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AllergenInfoKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AllergenInfoKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AllergenInfo extends AllergenInfo {
  @override
  final String code;
  @override
  final String name;
  @override
  final AllergenInfoKindEnum kind;

  factory _$AllergenInfo([void Function(AllergenInfoBuilder)? updates]) =>
      (AllergenInfoBuilder()..update(updates))._build();

  _$AllergenInfo._({required this.code, required this.name, required this.kind})
      : super._();
  @override
  AllergenInfo rebuild(void Function(AllergenInfoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AllergenInfoBuilder toBuilder() => AllergenInfoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AllergenInfo &&
        code == other.code &&
        name == other.name &&
        kind == other.kind;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AllergenInfo')
          ..add('code', code)
          ..add('name', name)
          ..add('kind', kind))
        .toString();
  }
}

class AllergenInfoBuilder
    implements Builder<AllergenInfo, AllergenInfoBuilder> {
  _$AllergenInfo? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AllergenInfoKindEnum? _kind;
  AllergenInfoKindEnum? get kind => _$this._kind;
  set kind(AllergenInfoKindEnum? kind) => _$this._kind = kind;

  AllergenInfoBuilder() {
    AllergenInfo._defaults(this);
  }

  AllergenInfoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _name = $v.name;
      _kind = $v.kind;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AllergenInfo other) {
    _$v = other as _$AllergenInfo;
  }

  @override
  void update(void Function(AllergenInfoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AllergenInfo build() => _build();

  _$AllergenInfo _build() {
    final _$result = _$v ??
        _$AllergenInfo._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AllergenInfo', 'code'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AllergenInfo', 'name'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'AllergenInfo', 'kind'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
