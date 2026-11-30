// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooking_session_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CookingSessionOut extends CookingSessionOut {
  @override
  final String recipeId;
  @override
  final String? servings;
  @override
  final MeasurementSystem? measurementSystem;
  @override
  final String? currentStepId;
  @override
  final BuiltList<String> checkedIngredientIds;
  @override
  final BuiltList<String> completedStepIds;
  @override
  final BuiltList<TimerState> timers;
  @override
  final DateTime updatedAt;

  factory _$CookingSessionOut(
          [void Function(CookingSessionOutBuilder)? updates]) =>
      (CookingSessionOutBuilder()..update(updates))._build();

  _$CookingSessionOut._(
      {required this.recipeId,
      this.servings,
      this.measurementSystem,
      this.currentStepId,
      required this.checkedIngredientIds,
      required this.completedStepIds,
      required this.timers,
      required this.updatedAt})
      : super._();
  @override
  CookingSessionOut rebuild(void Function(CookingSessionOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CookingSessionOutBuilder toBuilder() =>
      CookingSessionOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CookingSessionOut &&
        recipeId == other.recipeId &&
        servings == other.servings &&
        measurementSystem == other.measurementSystem &&
        currentStepId == other.currentStepId &&
        checkedIngredientIds == other.checkedIngredientIds &&
        completedStepIds == other.completedStepIds &&
        timers == other.timers &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jc(_$hash, servings.hashCode);
    _$hash = $jc(_$hash, measurementSystem.hashCode);
    _$hash = $jc(_$hash, currentStepId.hashCode);
    _$hash = $jc(_$hash, checkedIngredientIds.hashCode);
    _$hash = $jc(_$hash, completedStepIds.hashCode);
    _$hash = $jc(_$hash, timers.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CookingSessionOut')
          ..add('recipeId', recipeId)
          ..add('servings', servings)
          ..add('measurementSystem', measurementSystem)
          ..add('currentStepId', currentStepId)
          ..add('checkedIngredientIds', checkedIngredientIds)
          ..add('completedStepIds', completedStepIds)
          ..add('timers', timers)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class CookingSessionOutBuilder
    implements Builder<CookingSessionOut, CookingSessionOutBuilder> {
  _$CookingSessionOut? _$v;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  String? _servings;
  String? get servings => _$this._servings;
  set servings(String? servings) => _$this._servings = servings;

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

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  CookingSessionOutBuilder() {
    CookingSessionOut._defaults(this);
  }

  CookingSessionOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _recipeId = $v.recipeId;
      _servings = $v.servings;
      _measurementSystem = $v.measurementSystem;
      _currentStepId = $v.currentStepId;
      _checkedIngredientIds = $v.checkedIngredientIds.toBuilder();
      _completedStepIds = $v.completedStepIds.toBuilder();
      _timers = $v.timers.toBuilder();
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CookingSessionOut other) {
    _$v = other as _$CookingSessionOut;
  }

  @override
  void update(void Function(CookingSessionOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CookingSessionOut build() => _build();

  _$CookingSessionOut _build() {
    _$CookingSessionOut _$result;
    try {
      _$result = _$v ??
          _$CookingSessionOut._(
            recipeId: BuiltValueNullFieldError.checkNotNull(
                recipeId, r'CookingSessionOut', 'recipeId'),
            servings: servings,
            measurementSystem: measurementSystem,
            currentStepId: currentStepId,
            checkedIngredientIds: checkedIngredientIds.build(),
            completedStepIds: completedStepIds.build(),
            timers: timers.build(),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'CookingSessionOut', 'updatedAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'checkedIngredientIds';
        checkedIngredientIds.build();
        _$failedField = 'completedStepIds';
        completedStepIds.build();
        _$failedField = 'timers';
        timers.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CookingSessionOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
