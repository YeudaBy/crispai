// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'times_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TimesIn extends TimesIn {
  @override
  final int? prepMinutes;
  @override
  final int? cookMinutes;
  @override
  final int? restMinutes;

  factory _$TimesIn([void Function(TimesInBuilder)? updates]) =>
      (TimesInBuilder()..update(updates))._build();

  _$TimesIn._({this.prepMinutes, this.cookMinutes, this.restMinutes})
      : super._();
  @override
  TimesIn rebuild(void Function(TimesInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimesInBuilder toBuilder() => TimesInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TimesIn &&
        prepMinutes == other.prepMinutes &&
        cookMinutes == other.cookMinutes &&
        restMinutes == other.restMinutes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, prepMinutes.hashCode);
    _$hash = $jc(_$hash, cookMinutes.hashCode);
    _$hash = $jc(_$hash, restMinutes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TimesIn')
          ..add('prepMinutes', prepMinutes)
          ..add('cookMinutes', cookMinutes)
          ..add('restMinutes', restMinutes))
        .toString();
  }
}

class TimesInBuilder implements Builder<TimesIn, TimesInBuilder> {
  _$TimesIn? _$v;

  int? _prepMinutes;
  int? get prepMinutes => _$this._prepMinutes;
  set prepMinutes(int? prepMinutes) => _$this._prepMinutes = prepMinutes;

  int? _cookMinutes;
  int? get cookMinutes => _$this._cookMinutes;
  set cookMinutes(int? cookMinutes) => _$this._cookMinutes = cookMinutes;

  int? _restMinutes;
  int? get restMinutes => _$this._restMinutes;
  set restMinutes(int? restMinutes) => _$this._restMinutes = restMinutes;

  TimesInBuilder() {
    TimesIn._defaults(this);
  }

  TimesInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _prepMinutes = $v.prepMinutes;
      _cookMinutes = $v.cookMinutes;
      _restMinutes = $v.restMinutes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TimesIn other) {
    _$v = other as _$TimesIn;
  }

  @override
  void update(void Function(TimesInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TimesIn build() => _build();

  _$TimesIn _build() {
    final _$result = _$v ??
        _$TimesIn._(
          prepMinutes: prepMinutes,
          cookMinutes: cookMinutes,
          restMinutes: restMinutes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
