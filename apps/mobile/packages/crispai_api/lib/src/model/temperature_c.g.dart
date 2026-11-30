// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'temperature_c.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TemperatureC extends TemperatureC {
  @override
  final AnyOf anyOf;

  factory _$TemperatureC([void Function(TemperatureCBuilder)? updates]) =>
      (TemperatureCBuilder()..update(updates))._build();

  _$TemperatureC._({required this.anyOf}) : super._();
  @override
  TemperatureC rebuild(void Function(TemperatureCBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TemperatureCBuilder toBuilder() => TemperatureCBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TemperatureC && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'TemperatureC')..add('anyOf', anyOf))
        .toString();
  }
}

class TemperatureCBuilder
    implements Builder<TemperatureC, TemperatureCBuilder> {
  _$TemperatureC? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  TemperatureCBuilder() {
    TemperatureC._defaults(this);
  }

  TemperatureCBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TemperatureC other) {
    _$v = other as _$TemperatureC;
  }

  @override
  void update(void Function(TemperatureCBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TemperatureC build() => _build();

  _$TemperatureC _build() {
    final _$result = _$v ??
        _$TemperatureC._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'TemperatureC', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
