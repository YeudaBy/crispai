// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step_in_ingredient_ids_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StepInIngredientIdsInner extends StepInIngredientIdsInner {
  @override
  final AnyOf anyOf;

  factory _$StepInIngredientIdsInner(
          [void Function(StepInIngredientIdsInnerBuilder)? updates]) =>
      (StepInIngredientIdsInnerBuilder()..update(updates))._build();

  _$StepInIngredientIdsInner._({required this.anyOf}) : super._();
  @override
  StepInIngredientIdsInner rebuild(
          void Function(StepInIngredientIdsInnerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StepInIngredientIdsInnerBuilder toBuilder() =>
      StepInIngredientIdsInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StepInIngredientIdsInner && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'StepInIngredientIdsInner')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class StepInIngredientIdsInnerBuilder
    implements
        Builder<StepInIngredientIdsInner, StepInIngredientIdsInnerBuilder> {
  _$StepInIngredientIdsInner? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  StepInIngredientIdsInnerBuilder() {
    StepInIngredientIdsInner._defaults(this);
  }

  StepInIngredientIdsInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StepInIngredientIdsInner other) {
    _$v = other as _$StepInIngredientIdsInner;
  }

  @override
  void update(void Function(StepInIngredientIdsInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StepInIngredientIdsInner build() => _build();

  _$StepInIngredientIdsInner _build() {
    final _$result = _$v ??
        _$StepInIngredientIdsInner._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'StepInIngredientIdsInner', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
