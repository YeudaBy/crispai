// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TimerState extends TimerState {
  @override
  final String timerId;
  @override
  final DateTime? startedAt;
  @override
  final int? pausedRemaining;

  factory _$TimerState([void Function(TimerStateBuilder)? updates]) =>
      (TimerStateBuilder()..update(updates))._build();

  _$TimerState._({required this.timerId, this.startedAt, this.pausedRemaining})
      : super._();
  @override
  TimerState rebuild(void Function(TimerStateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimerStateBuilder toBuilder() => TimerStateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TimerState &&
        timerId == other.timerId &&
        startedAt == other.startedAt &&
        pausedRemaining == other.pausedRemaining;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, timerId.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, pausedRemaining.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TimerState')
          ..add('timerId', timerId)
          ..add('startedAt', startedAt)
          ..add('pausedRemaining', pausedRemaining))
        .toString();
  }
}

class TimerStateBuilder implements Builder<TimerState, TimerStateBuilder> {
  _$TimerState? _$v;

  String? _timerId;
  String? get timerId => _$this._timerId;
  set timerId(String? timerId) => _$this._timerId = timerId;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  int? _pausedRemaining;
  int? get pausedRemaining => _$this._pausedRemaining;
  set pausedRemaining(int? pausedRemaining) =>
      _$this._pausedRemaining = pausedRemaining;

  TimerStateBuilder() {
    TimerState._defaults(this);
  }

  TimerStateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _timerId = $v.timerId;
      _startedAt = $v.startedAt;
      _pausedRemaining = $v.pausedRemaining;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TimerState other) {
    _$v = other as _$TimerState;
  }

  @override
  void update(void Function(TimerStateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TimerState build() => _build();

  _$TimerState _build() {
    final _$result = _$v ??
        _$TimerState._(
          timerId: BuiltValueNullFieldError.checkNotNull(
              timerId, r'TimerState', 'timerId'),
          startedAt: startedAt,
          pausedRemaining: pausedRemaining,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
