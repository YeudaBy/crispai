// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'servings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Servings extends Servings {
  @override
  final String amount;
  @override
  final String unit;

  factory _$Servings([void Function(ServingsBuilder)? updates]) =>
      (ServingsBuilder()..update(updates))._build();

  _$Servings._({required this.amount, required this.unit}) : super._();
  @override
  Servings rebuild(void Function(ServingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ServingsBuilder toBuilder() => ServingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Servings && amount == other.amount && unit == other.unit;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amount.hashCode);
    _$hash = $jc(_$hash, unit.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Servings')
          ..add('amount', amount)
          ..add('unit', unit))
        .toString();
  }
}

class ServingsBuilder implements Builder<Servings, ServingsBuilder> {
  _$Servings? _$v;

  String? _amount;
  String? get amount => _$this._amount;
  set amount(String? amount) => _$this._amount = amount;

  String? _unit;
  String? get unit => _$this._unit;
  set unit(String? unit) => _$this._unit = unit;

  ServingsBuilder() {
    Servings._defaults(this);
  }

  ServingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amount = $v.amount;
      _unit = $v.unit;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Servings other) {
    _$v = other as _$Servings;
  }

  @override
  void update(void Function(ServingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Servings build() => _build();

  _$Servings _build() {
    final _$result = _$v ??
        _$Servings._(
          amount: BuiltValueNullFieldError.checkNotNull(
              amount, r'Servings', 'amount'),
          unit:
              BuiltValueNullFieldError.checkNotNull(unit, r'Servings', 'unit'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
