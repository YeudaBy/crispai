// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eligibility_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EligibilityItem extends EligibilityItem {
  @override
  final EligibilityCheck check;
  @override
  final bool met;
  @override
  final int? required_;
  @override
  final int? current;

  factory _$EligibilityItem([void Function(EligibilityItemBuilder)? updates]) =>
      (EligibilityItemBuilder()..update(updates))._build();

  _$EligibilityItem._(
      {required this.check, required this.met, this.required_, this.current})
      : super._();
  @override
  EligibilityItem rebuild(void Function(EligibilityItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EligibilityItemBuilder toBuilder() => EligibilityItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EligibilityItem &&
        check == other.check &&
        met == other.met &&
        required_ == other.required_ &&
        current == other.current;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, check.hashCode);
    _$hash = $jc(_$hash, met.hashCode);
    _$hash = $jc(_$hash, required_.hashCode);
    _$hash = $jc(_$hash, current.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EligibilityItem')
          ..add('check', check)
          ..add('met', met)
          ..add('required_', required_)
          ..add('current', current))
        .toString();
  }
}

class EligibilityItemBuilder
    implements Builder<EligibilityItem, EligibilityItemBuilder> {
  _$EligibilityItem? _$v;

  EligibilityCheck? _check;
  EligibilityCheck? get check => _$this._check;
  set check(EligibilityCheck? check) => _$this._check = check;

  bool? _met;
  bool? get met => _$this._met;
  set met(bool? met) => _$this._met = met;

  int? _required_;
  int? get required_ => _$this._required_;
  set required_(int? required_) => _$this._required_ = required_;

  int? _current;
  int? get current => _$this._current;
  set current(int? current) => _$this._current = current;

  EligibilityItemBuilder() {
    EligibilityItem._defaults(this);
  }

  EligibilityItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _check = $v.check;
      _met = $v.met;
      _required_ = $v.required_;
      _current = $v.current;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EligibilityItem other) {
    _$v = other as _$EligibilityItem;
  }

  @override
  void update(void Function(EligibilityItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EligibilityItem build() => _build();

  _$EligibilityItem _build() {
    final _$result = _$v ??
        _$EligibilityItem._(
          check: BuiltValueNullFieldError.checkNotNull(
              check, r'EligibilityItem', 'check'),
          met: BuiltValueNullFieldError.checkNotNull(
              met, r'EligibilityItem', 'met'),
          required_: required_,
          current: current,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
