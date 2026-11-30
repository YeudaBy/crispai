// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TimerIn extends TimerIn {
  @override
  final IngredientLineInId? id;
  @override
  final String? label;
  @override
  final int durationSeconds;

  factory _$TimerIn([void Function(TimerInBuilder)? updates]) =>
      (TimerInBuilder()..update(updates))._build();

  _$TimerIn._({this.id, this.label, required this.durationSeconds}) : super._();
  @override
  TimerIn rebuild(void Function(TimerInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimerInBuilder toBuilder() => TimerInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TimerIn &&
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
    return (newBuiltValueToStringHelper(r'TimerIn')
          ..add('id', id)
          ..add('label', label)
          ..add('durationSeconds', durationSeconds))
        .toString();
  }
}

class TimerInBuilder implements Builder<TimerIn, TimerInBuilder> {
  _$TimerIn? _$v;

  IngredientLineInIdBuilder? _id;
  IngredientLineInIdBuilder get id =>
      _$this._id ??= IngredientLineInIdBuilder();
  set id(IngredientLineInIdBuilder? id) => _$this._id = id;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  int? _durationSeconds;
  int? get durationSeconds => _$this._durationSeconds;
  set durationSeconds(int? durationSeconds) =>
      _$this._durationSeconds = durationSeconds;

  TimerInBuilder() {
    TimerIn._defaults(this);
  }

  TimerInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id?.toBuilder();
      _label = $v.label;
      _durationSeconds = $v.durationSeconds;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TimerIn other) {
    _$v = other as _$TimerIn;
  }

  @override
  void update(void Function(TimerInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TimerIn build() => _build();

  _$TimerIn _build() {
    _$TimerIn _$result;
    try {
      _$result = _$v ??
          _$TimerIn._(
            id: _id?.build(),
            label: label,
            durationSeconds: BuiltValueNullFieldError.checkNotNull(
                durationSeconds, r'TimerIn', 'durationSeconds'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'id';
        _id?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TimerIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
