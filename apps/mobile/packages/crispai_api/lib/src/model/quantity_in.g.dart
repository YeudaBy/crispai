// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quantity_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$QuantityIn extends QuantityIn {
  @override
  final Min min;
  @override
  final Max? max;

  factory _$QuantityIn([void Function(QuantityInBuilder)? updates]) =>
      (QuantityInBuilder()..update(updates))._build();

  _$QuantityIn._({required this.min, this.max}) : super._();
  @override
  QuantityIn rebuild(void Function(QuantityInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  QuantityInBuilder toBuilder() => QuantityInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is QuantityIn && min == other.min && max == other.max;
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
    return (newBuiltValueToStringHelper(r'QuantityIn')
          ..add('min', min)
          ..add('max', max))
        .toString();
  }
}

class QuantityInBuilder implements Builder<QuantityIn, QuantityInBuilder> {
  _$QuantityIn? _$v;

  MinBuilder? _min;
  MinBuilder get min => _$this._min ??= MinBuilder();
  set min(MinBuilder? min) => _$this._min = min;

  MaxBuilder? _max;
  MaxBuilder get max => _$this._max ??= MaxBuilder();
  set max(MaxBuilder? max) => _$this._max = max;

  QuantityInBuilder() {
    QuantityIn._defaults(this);
  }

  QuantityInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _min = $v.min.toBuilder();
      _max = $v.max?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(QuantityIn other) {
    _$v = other as _$QuantityIn;
  }

  @override
  void update(void Function(QuantityInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  QuantityIn build() => _build();

  _$QuantityIn _build() {
    _$QuantityIn _$result;
    try {
      _$result = _$v ??
          _$QuantityIn._(
            min: min.build(),
            max: _max?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'min';
        min.build();
        _$failedField = 'max';
        _max?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'QuantityIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
