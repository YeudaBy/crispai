// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UnitRef extends UnitRef {
  @override
  final String code;
  @override
  final String name;

  factory _$UnitRef([void Function(UnitRefBuilder)? updates]) =>
      (UnitRefBuilder()..update(updates))._build();

  _$UnitRef._({required this.code, required this.name}) : super._();
  @override
  UnitRef rebuild(void Function(UnitRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UnitRefBuilder toBuilder() => UnitRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UnitRef && code == other.code && name == other.name;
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
    return (newBuiltValueToStringHelper(r'UnitRef')
          ..add('code', code)
          ..add('name', name))
        .toString();
  }
}

class UnitRefBuilder implements Builder<UnitRef, UnitRefBuilder> {
  _$UnitRef? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  UnitRefBuilder() {
    UnitRef._defaults(this);
  }

  UnitRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UnitRef other) {
    _$v = other as _$UnitRef;
  }

  @override
  void update(void Function(UnitRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UnitRef build() => _build();

  _$UnitRef _build() {
    final _$result = _$v ??
        _$UnitRef._(
          code: BuiltValueNullFieldError.checkNotNull(code, r'UnitRef', 'code'),
          name: BuiltValueNullFieldError.checkNotNull(name, r'UnitRef', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
