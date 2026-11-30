// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'field_error_loc_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FieldErrorLocInner extends FieldErrorLocInner {
  @override
  final AnyOf anyOf;

  factory _$FieldErrorLocInner(
          [void Function(FieldErrorLocInnerBuilder)? updates]) =>
      (FieldErrorLocInnerBuilder()..update(updates))._build();

  _$FieldErrorLocInner._({required this.anyOf}) : super._();
  @override
  FieldErrorLocInner rebuild(
          void Function(FieldErrorLocInnerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FieldErrorLocInnerBuilder toBuilder() =>
      FieldErrorLocInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FieldErrorLocInner && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'FieldErrorLocInner')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class FieldErrorLocInnerBuilder
    implements Builder<FieldErrorLocInner, FieldErrorLocInnerBuilder> {
  _$FieldErrorLocInner? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  FieldErrorLocInnerBuilder() {
    FieldErrorLocInner._defaults(this);
  }

  FieldErrorLocInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FieldErrorLocInner other) {
    _$v = other as _$FieldErrorLocInner;
  }

  @override
  void update(void Function(FieldErrorLocInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FieldErrorLocInner build() => _build();

  _$FieldErrorLocInner _build() {
    final _$result = _$v ??
        _$FieldErrorLocInner._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'FieldErrorLocInner', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
