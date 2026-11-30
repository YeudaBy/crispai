// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'times.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Times extends Times {
  @override
  final int? prepMinutes;
  @override
  final int? cookMinutes;
  @override
  final int? restMinutes;
  @override
  final int? totalMinutes;

  factory _$Times([void Function(TimesBuilder)? updates]) =>
      (TimesBuilder()..update(updates))._build();

  _$Times._(
      {this.prepMinutes, this.cookMinutes, this.restMinutes, this.totalMinutes})
      : super._();
  @override
  Times rebuild(void Function(TimesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimesBuilder toBuilder() => TimesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Times &&
        prepMinutes == other.prepMinutes &&
        cookMinutes == other.cookMinutes &&
        restMinutes == other.restMinutes &&
        totalMinutes == other.totalMinutes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, prepMinutes.hashCode);
    _$hash = $jc(_$hash, cookMinutes.hashCode);
    _$hash = $jc(_$hash, restMinutes.hashCode);
    _$hash = $jc(_$hash, totalMinutes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Times')
          ..add('prepMinutes', prepMinutes)
          ..add('cookMinutes', cookMinutes)
          ..add('restMinutes', restMinutes)
          ..add('totalMinutes', totalMinutes))
        .toString();
  }
}

class TimesBuilder implements Builder<Times, TimesBuilder> {
  _$Times? _$v;

  int? _prepMinutes;
  int? get prepMinutes => _$this._prepMinutes;
  set prepMinutes(int? prepMinutes) => _$this._prepMinutes = prepMinutes;

  int? _cookMinutes;
  int? get cookMinutes => _$this._cookMinutes;
  set cookMinutes(int? cookMinutes) => _$this._cookMinutes = cookMinutes;

  int? _restMinutes;
  int? get restMinutes => _$this._restMinutes;
  set restMinutes(int? restMinutes) => _$this._restMinutes = restMinutes;

  int? _totalMinutes;
  int? get totalMinutes => _$this._totalMinutes;
  set totalMinutes(int? totalMinutes) => _$this._totalMinutes = totalMinutes;

  TimesBuilder() {
    Times._defaults(this);
  }

  TimesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _prepMinutes = $v.prepMinutes;
      _cookMinutes = $v.cookMinutes;
      _restMinutes = $v.restMinutes;
      _totalMinutes = $v.totalMinutes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Times other) {
    _$v = other as _$Times;
  }

  @override
  void update(void Function(TimesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Times build() => _build();

  _$Times _build() {
    final _$result = _$v ??
        _$Times._(
          prepMinutes: prepMinutes,
          cookMinutes: cookMinutes,
          restMinutes: restMinutes,
          totalMinutes: totalMinutes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
