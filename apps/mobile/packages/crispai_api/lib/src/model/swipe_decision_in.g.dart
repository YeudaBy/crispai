// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swipe_decision_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SwipeDecisionIn extends SwipeDecisionIn {
  @override
  final SwipeAction action;

  factory _$SwipeDecisionIn([void Function(SwipeDecisionInBuilder)? updates]) =>
      (SwipeDecisionInBuilder()..update(updates))._build();

  _$SwipeDecisionIn._({required this.action}) : super._();
  @override
  SwipeDecisionIn rebuild(void Function(SwipeDecisionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SwipeDecisionInBuilder toBuilder() => SwipeDecisionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SwipeDecisionIn && action == other.action;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SwipeDecisionIn')
          ..add('action', action))
        .toString();
  }
}

class SwipeDecisionInBuilder
    implements Builder<SwipeDecisionIn, SwipeDecisionInBuilder> {
  _$SwipeDecisionIn? _$v;

  SwipeAction? _action;
  SwipeAction? get action => _$this._action;
  set action(SwipeAction? action) => _$this._action = action;

  SwipeDecisionInBuilder() {
    SwipeDecisionIn._defaults(this);
  }

  SwipeDecisionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SwipeDecisionIn other) {
    _$v = other as _$SwipeDecisionIn;
  }

  @override
  void update(void Function(SwipeDecisionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SwipeDecisionIn build() => _build();

  _$SwipeDecisionIn _build() {
    final _$result = _$v ??
        _$SwipeDecisionIn._(
          action: BuiltValueNullFieldError.checkNotNull(
              action, r'SwipeDecisionIn', 'action'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
