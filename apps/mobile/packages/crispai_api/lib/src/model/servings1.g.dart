// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'servings1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Servings1 extends Servings1 {
  @override
  final AnyOf anyOf;

  factory _$Servings1([void Function(Servings1Builder)? updates]) =>
      (Servings1Builder()..update(updates))._build();

  _$Servings1._({required this.anyOf}) : super._();
  @override
  Servings1 rebuild(void Function(Servings1Builder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Servings1Builder toBuilder() => Servings1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Servings1 && anyOf == other.anyOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, anyOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Servings1')..add('anyOf', anyOf))
        .toString();
  }
}

class Servings1Builder implements Builder<Servings1, Servings1Builder> {
  _$Servings1? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Servings1Builder() {
    Servings1._defaults(this);
  }

  Servings1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Servings1 other) {
    _$v = other as _$Servings1;
  }

  @override
  void update(void Function(Servings1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Servings1 build() => _build();

  _$Servings1 _build() {
    final _$result = _$v ??
        _$Servings1._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'Servings1', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
