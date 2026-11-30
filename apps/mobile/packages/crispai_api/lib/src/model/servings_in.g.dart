// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'servings_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ServingsIn extends ServingsIn {
  @override
  final Amount? amount;
  @override
  final String? unit;

  factory _$ServingsIn([void Function(ServingsInBuilder)? updates]) =>
      (ServingsInBuilder()..update(updates))._build();

  _$ServingsIn._({this.amount, this.unit}) : super._();
  @override
  ServingsIn rebuild(void Function(ServingsInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ServingsInBuilder toBuilder() => ServingsInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ServingsIn && amount == other.amount && unit == other.unit;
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
    return (newBuiltValueToStringHelper(r'ServingsIn')
          ..add('amount', amount)
          ..add('unit', unit))
        .toString();
  }
}

class ServingsInBuilder implements Builder<ServingsIn, ServingsInBuilder> {
  _$ServingsIn? _$v;

  AmountBuilder? _amount;
  AmountBuilder get amount => _$this._amount ??= AmountBuilder();
  set amount(AmountBuilder? amount) => _$this._amount = amount;

  String? _unit;
  String? get unit => _$this._unit;
  set unit(String? unit) => _$this._unit = unit;

  ServingsInBuilder() {
    ServingsIn._defaults(this);
  }

  ServingsInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amount = $v.amount?.toBuilder();
      _unit = $v.unit;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ServingsIn other) {
    _$v = other as _$ServingsIn;
  }

  @override
  void update(void Function(ServingsInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ServingsIn build() => _build();

  _$ServingsIn _build() {
    _$ServingsIn _$result;
    try {
      _$result = _$v ??
          _$ServingsIn._(
            amount: _amount?.build(),
            unit: unit,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'amount';
        _amount?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ServingsIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
