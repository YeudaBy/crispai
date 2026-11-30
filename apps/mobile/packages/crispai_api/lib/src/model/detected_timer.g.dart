// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'detected_timer.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DetectedTimer extends DetectedTimer {
  @override
  final int durationSeconds;
  @override
  final int? maxSeconds;
  @override
  final int start;
  @override
  final int end;
  @override
  final String text;

  factory _$DetectedTimer([void Function(DetectedTimerBuilder)? updates]) =>
      (DetectedTimerBuilder()..update(updates))._build();

  _$DetectedTimer._(
      {required this.durationSeconds,
      this.maxSeconds,
      required this.start,
      required this.end,
      required this.text})
      : super._();
  @override
  DetectedTimer rebuild(void Function(DetectedTimerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DetectedTimerBuilder toBuilder() => DetectedTimerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DetectedTimer &&
        durationSeconds == other.durationSeconds &&
        maxSeconds == other.maxSeconds &&
        start == other.start &&
        end == other.end &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, durationSeconds.hashCode);
    _$hash = $jc(_$hash, maxSeconds.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DetectedTimer')
          ..add('durationSeconds', durationSeconds)
          ..add('maxSeconds', maxSeconds)
          ..add('start', start)
          ..add('end', end)
          ..add('text', text))
        .toString();
  }
}

class DetectedTimerBuilder
    implements Builder<DetectedTimer, DetectedTimerBuilder> {
  _$DetectedTimer? _$v;

  int? _durationSeconds;
  int? get durationSeconds => _$this._durationSeconds;
  set durationSeconds(int? durationSeconds) =>
      _$this._durationSeconds = durationSeconds;

  int? _maxSeconds;
  int? get maxSeconds => _$this._maxSeconds;
  set maxSeconds(int? maxSeconds) => _$this._maxSeconds = maxSeconds;

  int? _start;
  int? get start => _$this._start;
  set start(int? start) => _$this._start = start;

  int? _end;
  int? get end => _$this._end;
  set end(int? end) => _$this._end = end;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  DetectedTimerBuilder() {
    DetectedTimer._defaults(this);
  }

  DetectedTimerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _durationSeconds = $v.durationSeconds;
      _maxSeconds = $v.maxSeconds;
      _start = $v.start;
      _end = $v.end;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DetectedTimer other) {
    _$v = other as _$DetectedTimer;
  }

  @override
  void update(void Function(DetectedTimerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DetectedTimer build() => _build();

  _$DetectedTimer _build() {
    final _$result = _$v ??
        _$DetectedTimer._(
          durationSeconds: BuiltValueNullFieldError.checkNotNull(
              durationSeconds, r'DetectedTimer', 'durationSeconds'),
          maxSeconds: maxSeconds,
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'DetectedTimer', 'start'),
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'DetectedTimer', 'end'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'DetectedTimer', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
