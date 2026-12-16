// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swipe_decision.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SwipeDecision extends SwipeDecision {
  @override
  final String recipeId;
  @override
  final SwipeAction action;
  @override
  final bool saved;
  @override
  final int saveCount;

  factory _$SwipeDecision([void Function(SwipeDecisionBuilder)? updates]) =>
      (SwipeDecisionBuilder()..update(updates))._build();

  _$SwipeDecision._(
      {required this.recipeId,
      required this.action,
      required this.saved,
      required this.saveCount})
      : super._();
  @override
  SwipeDecision rebuild(void Function(SwipeDecisionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SwipeDecisionBuilder toBuilder() => SwipeDecisionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SwipeDecision &&
        recipeId == other.recipeId &&
        action == other.action &&
        saved == other.saved &&
        saveCount == other.saveCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, saved.hashCode);
    _$hash = $jc(_$hash, saveCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SwipeDecision')
          ..add('recipeId', recipeId)
          ..add('action', action)
          ..add('saved', saved)
          ..add('saveCount', saveCount))
        .toString();
  }
}

class SwipeDecisionBuilder
    implements Builder<SwipeDecision, SwipeDecisionBuilder> {
  _$SwipeDecision? _$v;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  SwipeAction? _action;
  SwipeAction? get action => _$this._action;
  set action(SwipeAction? action) => _$this._action = action;

  bool? _saved;
  bool? get saved => _$this._saved;
  set saved(bool? saved) => _$this._saved = saved;

  int? _saveCount;
  int? get saveCount => _$this._saveCount;
  set saveCount(int? saveCount) => _$this._saveCount = saveCount;

  SwipeDecisionBuilder() {
    SwipeDecision._defaults(this);
  }

  SwipeDecisionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _recipeId = $v.recipeId;
      _action = $v.action;
      _saved = $v.saved;
      _saveCount = $v.saveCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SwipeDecision other) {
    _$v = other as _$SwipeDecision;
  }

  @override
  void update(void Function(SwipeDecisionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SwipeDecision build() => _build();

  _$SwipeDecision _build() {
    final _$result = _$v ??
        _$SwipeDecision._(
          recipeId: BuiltValueNullFieldError.checkNotNull(
              recipeId, r'SwipeDecision', 'recipeId'),
          action: BuiltValueNullFieldError.checkNotNull(
              action, r'SwipeDecision', 'action'),
          saved: BuiltValueNullFieldError.checkNotNull(
              saved, r'SwipeDecision', 'saved'),
          saveCount: BuiltValueNullFieldError.checkNotNull(
              saveCount, r'SwipeDecision', 'saveCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
