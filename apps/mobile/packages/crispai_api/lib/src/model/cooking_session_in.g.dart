// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooking_session_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CookingSessionIn extends CookingSessionIn {
  @override
  final Servings2? servings;
  @override
  final MeasurementSystem? measurementSystem;
  @override
  final String? currentStepId;
  @override
  final BuiltList<String>? checkedIngredientIds;
  @override
  final BuiltList<String>? completedStepIds;
  @override
  final BuiltList<TimerState>? timers;

  factory _$CookingSessionIn(
          [void Function(CookingSessionInBuilder)? updates]) =>
      (CookingSessionInBuilder()..update(updates))._build();

  _$CookingSessionIn._(
      {this.servings,
      this.measurementSystem,
      this.currentStepId,
      this.checkedIngredientIds,
      this.completedStepIds,
      this.timers})
      : super._();
  @override
  CookingSessionIn rebuild(void Function(CookingSessionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CookingSessionInBuilder toBuilder() =>
      CookingSessionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CookingSessionIn &&
        servings == other.servings &&
        measurementSystem == other.measurementSystem &&
        currentStepId == other.currentStepId &&
        checkedIngredientIds == other.checkedIngredientIds &&
        completedStepIds == other.completedStepIds &&
        timers == other.timers;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, servings.hashCode);
    _$hash = $jc(_$hash, measurementSystem.hashCode);
    _$hash = $jc(_$hash, currentStepId.hashCode);
    _$hash = $jc(_$hash, checkedIngredientIds.hashCode);
    _$hash = $jc(_$hash, completedStepIds.hashCode);
    _$hash = $jc(_$hash, timers.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CookingSessionIn')
          ..add('servings', servings)
          ..add('measurementSystem', measurementSystem)
          ..add('currentStepId', currentStepId)
          ..add('checkedIngredientIds', checkedIngredientIds)
          ..add('completedStepIds', completedStepIds)
          ..add('timers', timers))
        .toString();
  }
}

class CookingSessionInBuilder
    implements Builder<CookingSessionIn, CookingSessionInBuilder> {
  _$CookingSessionIn? _$v;

  Servings2Builder? _servings;
  Servings2Builder get servings => _$this._servings ??= Servings2Builder();
  set servings(Servings2Builder? servings) => _$this._servings = servings;

  MeasurementSystem? _measurementSystem;
  MeasurementSystem? get measurementSystem => _$this._measurementSystem;
  set measurementSystem(MeasurementSystem? measurementSystem) =>
      _$this._measurementSystem = measurementSystem;

  String? _currentStepId;
  String? get currentStepId => _$this._currentStepId;
  set currentStepId(String? currentStepId) =>
      _$this._currentStepId = currentStepId;

  ListBuilder<String>? _checkedIngredientIds;
  ListBuilder<String> get checkedIngredientIds =>
      _$this._checkedIngredientIds ??= ListBuilder<String>();
  set checkedIngredientIds(ListBuilder<String>? checkedIngredientIds) =>
      _$this._checkedIngredientIds = checkedIngredientIds;

  ListBuilder<String>? _completedStepIds;
  ListBuilder<String> get completedStepIds =>
      _$this._completedStepIds ??= ListBuilder<String>();
  set completedStepIds(ListBuilder<String>? completedStepIds) =>
      _$this._completedStepIds = completedStepIds;

  ListBuilder<TimerState>? _timers;
  ListBuilder<TimerState> get timers =>
      _$this._timers ??= ListBuilder<TimerState>();
  set timers(ListBuilder<TimerState>? timers) => _$this._timers = timers;

  CookingSessionInBuilder() {
    CookingSessionIn._defaults(this);
  }

  CookingSessionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _servings = $v.servings?.toBuilder();
      _measurementSystem = $v.measurementSystem;
      _currentStepId = $v.currentStepId;
      _checkedIngredientIds = $v.checkedIngredientIds?.toBuilder();
      _completedStepIds = $v.completedStepIds?.toBuilder();
      _timers = $v.timers?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CookingSessionIn other) {
    _$v = other as _$CookingSessionIn;
  }

  @override
  void update(void Function(CookingSessionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CookingSessionIn build() => _build();

  _$CookingSessionIn _build() {
    _$CookingSessionIn _$result;
    try {
      _$result = _$v ??
          _$CookingSessionIn._(
            servings: _servings?.build(),
            measurementSystem: measurementSystem,
            currentStepId: currentStepId,
            checkedIngredientIds: _checkedIngredientIds?.build(),
            completedStepIds: _completedStepIds?.build(),
            timers: _timers?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'servings';
        _servings?.build();

        _$failedField = 'checkedIngredientIds';
        _checkedIngredientIds?.build();
        _$failedField = 'completedStepIds';
        _completedStepIds?.build();
        _$failedField = 'timers';
        _timers?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CookingSessionIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
