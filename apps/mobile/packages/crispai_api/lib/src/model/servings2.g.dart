// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'servings2.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Servings2 extends Servings2 {
  @override
  final AnyOf anyOf;

  factory _$Servings2([void Function(Servings2Builder)? updates]) =>
      (Servings2Builder()..update(updates))._build();

  _$Servings2._({required this.anyOf}) : super._();
  @override
  Servings2 rebuild(void Function(Servings2Builder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Servings2Builder toBuilder() => Servings2Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Servings2 && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'Servings2')..add('anyOf', anyOf))
        .toString();
  }
}

class Servings2Builder implements Builder<Servings2, Servings2Builder> {
  _$Servings2? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Servings2Builder() {
    Servings2._defaults(this);
  }

  Servings2Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Servings2 other) {
    _$v = other as _$Servings2;
  }

  @override
  void update(void Function(Servings2Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Servings2 build() => _build();

  _$Servings2 _build() {
    final _$result = _$v ??
        _$Servings2._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'Servings2', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
