// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiet_hours.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$QuietHours extends QuietHours {
  @override
  final bool? enabled;
  @override
  final String? start;
  @override
  final String? end;
  @override
  final String? timeZone;

  factory _$QuietHours([void Function(QuietHoursBuilder)? updates]) =>
      (QuietHoursBuilder()..update(updates))._build();

  _$QuietHours._({this.enabled, this.start, this.end, this.timeZone})
      : super._();
  @override
  QuietHours rebuild(void Function(QuietHoursBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  QuietHoursBuilder toBuilder() => QuietHoursBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is QuietHours &&
        enabled == other.enabled &&
        start == other.start &&
        end == other.end &&
        timeZone == other.timeZone;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, timeZone.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'QuietHours')
          ..add('enabled', enabled)
          ..add('start', start)
          ..add('end', end)
          ..add('timeZone', timeZone))
        .toString();
  }
}

class QuietHoursBuilder implements Builder<QuietHours, QuietHoursBuilder> {
  _$QuietHours? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  String? _start;
  String? get start => _$this._start;
  set start(String? start) => _$this._start = start;

  String? _end;
  String? get end => _$this._end;
  set end(String? end) => _$this._end = end;

  String? _timeZone;
  String? get timeZone => _$this._timeZone;
  set timeZone(String? timeZone) => _$this._timeZone = timeZone;

  QuietHoursBuilder() {
    QuietHours._defaults(this);
  }

  QuietHoursBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _start = $v.start;
      _end = $v.end;
      _timeZone = $v.timeZone;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(QuietHours other) {
    _$v = other as _$QuietHours;
  }

  @override
  void update(void Function(QuietHoursBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  QuietHours build() => _build();

  _$QuietHours _build() {
    final _$result = _$v ??
        _$QuietHours._(
          enabled: enabled,
          start: start,
          end: end,
          timeZone: timeZone,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
