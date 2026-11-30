// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scaling.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Scaling extends Scaling {
  @override
  final String servings;
  @override
  final String factor;
  @override
  final MeasurementSystem? system;

  factory _$Scaling([void Function(ScalingBuilder)? updates]) =>
      (ScalingBuilder()..update(updates))._build();

  _$Scaling._({required this.servings, required this.factor, this.system})
      : super._();
  @override
  Scaling rebuild(void Function(ScalingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScalingBuilder toBuilder() => ScalingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Scaling &&
        servings == other.servings &&
        factor == other.factor &&
        system == other.system;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, servings.hashCode);
    _$hash = $jc(_$hash, factor.hashCode);
    _$hash = $jc(_$hash, system.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Scaling')
          ..add('servings', servings)
          ..add('factor', factor)
          ..add('system', system))
        .toString();
  }
}

class ScalingBuilder implements Builder<Scaling, ScalingBuilder> {
  _$Scaling? _$v;

  String? _servings;
  String? get servings => _$this._servings;
  set servings(String? servings) => _$this._servings = servings;

  String? _factor;
  String? get factor => _$this._factor;
  set factor(String? factor) => _$this._factor = factor;

  MeasurementSystem? _system;
  MeasurementSystem? get system => _$this._system;
  set system(MeasurementSystem? system) => _$this._system = system;

  ScalingBuilder() {
    Scaling._defaults(this);
  }

  ScalingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _servings = $v.servings;
      _factor = $v.factor;
      _system = $v.system;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Scaling other) {
    _$v = other as _$Scaling;
  }

  @override
  void update(void Function(ScalingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Scaling build() => _build();

  _$Scaling _build() {
    final _$result = _$v ??
        _$Scaling._(
          servings: BuiltValueNullFieldError.checkNotNull(
              servings, r'Scaling', 'servings'),
          factor: BuiltValueNullFieldError.checkNotNull(
              factor, r'Scaling', 'factor'),
          system: system,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
