// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dietary_flag_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DietaryFlagOut extends DietaryFlagOut {
  @override
  final String code;
  @override
  final String name;

  factory _$DietaryFlagOut([void Function(DietaryFlagOutBuilder)? updates]) =>
      (DietaryFlagOutBuilder()..update(updates))._build();

  _$DietaryFlagOut._({required this.code, required this.name}) : super._();
  @override
  DietaryFlagOut rebuild(void Function(DietaryFlagOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DietaryFlagOutBuilder toBuilder() => DietaryFlagOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DietaryFlagOut && code == other.code && name == other.name;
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
    return (newBuiltValueToStringHelper(r'DietaryFlagOut')
          ..add('code', code)
          ..add('name', name))
        .toString();
  }
}

class DietaryFlagOutBuilder
    implements Builder<DietaryFlagOut, DietaryFlagOutBuilder> {
  _$DietaryFlagOut? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  DietaryFlagOutBuilder() {
    DietaryFlagOut._defaults(this);
  }

  DietaryFlagOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DietaryFlagOut other) {
    _$v = other as _$DietaryFlagOut;
  }

  @override
  void update(void Function(DietaryFlagOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DietaryFlagOut build() => _build();

  _$DietaryFlagOut _build() {
    final _$result = _$v ??
        _$DietaryFlagOut._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'DietaryFlagOut', 'code'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'DietaryFlagOut', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
