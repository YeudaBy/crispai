// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allergen_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AllergenOut extends AllergenOut {
  @override
  final String code;
  @override
  final String name;

  factory _$AllergenOut([void Function(AllergenOutBuilder)? updates]) =>
      (AllergenOutBuilder()..update(updates))._build();

  _$AllergenOut._({required this.code, required this.name}) : super._();
  @override
  AllergenOut rebuild(void Function(AllergenOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AllergenOutBuilder toBuilder() => AllergenOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AllergenOut && code == other.code && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AllergenOut')
          ..add('code', code)
          ..add('name', name))
        .toString();
  }
}

class AllergenOutBuilder implements Builder<AllergenOut, AllergenOutBuilder> {
  _$AllergenOut? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AllergenOutBuilder() {
    AllergenOut._defaults(this);
  }

  AllergenOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AllergenOut other) {
    _$v = other as _$AllergenOut;
  }

  @override
  void update(void Function(AllergenOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AllergenOut build() => _build();

  _$AllergenOut _build() {
    final _$result = _$v ??
        _$AllergenOut._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AllergenOut', 'code'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AllergenOut', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
