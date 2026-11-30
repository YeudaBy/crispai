// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Timer extends Timer {
  @override
  final String id;
  @override
  final String? label;
  @override
  final int durationSeconds;

  factory _$Timer([void Function(TimerBuilder)? updates]) =>
      (TimerBuilder()..update(updates))._build();

  _$Timer._({required this.id, this.label, required this.durationSeconds})
      : super._();
  @override
  Timer rebuild(void Function(TimerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimerBuilder toBuilder() => TimerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Timer &&
        id == other.id &&
        label == other.label &&
        durationSeconds == other.durationSeconds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, durationSeconds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Timer')
          ..add('id', id)
          ..add('label', label)
          ..add('durationSeconds', durationSeconds))
        .toString();
  }
}

class TimerBuilder implements Builder<Timer, TimerBuilder> {
  _$Timer? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  int? _durationSeconds;
  int? get durationSeconds => _$this._durationSeconds;
  set durationSeconds(int? durationSeconds) =>
      _$this._durationSeconds = durationSeconds;

  TimerBuilder() {
    Timer._defaults(this);
  }

  TimerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _label = $v.label;
      _durationSeconds = $v.durationSeconds;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Timer other) {
    _$v = other as _$Timer;
  }

  @override
  void update(void Function(TimerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Timer build() => _build();

  _$Timer _build() {
    final _$result = _$v ??
        _$Timer._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'Timer', 'id'),
          label: label,
          durationSeconds: BuiltValueNullFieldError.checkNotNull(
              durationSeconds, r'Timer', 'durationSeconds'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
