// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quantity.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Quantity extends Quantity {
  @override
  final String min;
  @override
  final String? max;

  factory _$Quantity([void Function(QuantityBuilder)? updates]) =>
      (QuantityBuilder()..update(updates))._build();

  _$Quantity._({required this.min, this.max}) : super._();
  @override
  Quantity rebuild(void Function(QuantityBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  QuantityBuilder toBuilder() => QuantityBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Quantity && min == other.min && max == other.max;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, min.hashCode);
    _$hash = $jc(_$hash, max.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Quantity')
          ..add('min', min)
          ..add('max', max))
        .toString();
  }
}

class QuantityBuilder implements Builder<Quantity, QuantityBuilder> {
  _$Quantity? _$v;

  String? _min;
  String? get min => _$this._min;
  set min(String? min) => _$this._min = min;

  String? _max;
  String? get max => _$this._max;
  set max(String? max) => _$this._max = max;

  QuantityBuilder() {
    Quantity._defaults(this);
  }

  QuantityBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _min = $v.min;
      _max = $v.max;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Quantity other) {
    _$v = other as _$Quantity;
  }

  @override
  void update(void Function(QuantityBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Quantity build() => _build();

  _$Quantity _build() {
    final _$result = _$v ??
        _$Quantity._(
          min: BuiltValueNullFieldError.checkNotNull(min, r'Quantity', 'min'),
          max: max,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
