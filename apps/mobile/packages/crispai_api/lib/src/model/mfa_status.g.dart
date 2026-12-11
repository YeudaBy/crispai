// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MfaStatus extends MfaStatus {
  @override
  final bool enrolled;
  @override
  final bool required_;
  @override
  final bool verified;

  factory _$MfaStatus([void Function(MfaStatusBuilder)? updates]) =>
      (MfaStatusBuilder()..update(updates))._build();

  _$MfaStatus._(
      {required this.enrolled, required this.required_, required this.verified})
      : super._();
  @override
  MfaStatus rebuild(void Function(MfaStatusBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MfaStatusBuilder toBuilder() => MfaStatusBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MfaStatus &&
        enrolled == other.enrolled &&
        required_ == other.required_ &&
        verified == other.verified;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enrolled.hashCode);
    _$hash = $jc(_$hash, required_.hashCode);
    _$hash = $jc(_$hash, verified.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MfaStatus')
          ..add('enrolled', enrolled)
          ..add('required_', required_)
          ..add('verified', verified))
        .toString();
  }
}

class MfaStatusBuilder implements Builder<MfaStatus, MfaStatusBuilder> {
  _$MfaStatus? _$v;

  bool? _enrolled;
  bool? get enrolled => _$this._enrolled;
  set enrolled(bool? enrolled) => _$this._enrolled = enrolled;

  bool? _required_;
  bool? get required_ => _$this._required_;
  set required_(bool? required_) => _$this._required_ = required_;

  bool? _verified;
  bool? get verified => _$this._verified;
  set verified(bool? verified) => _$this._verified = verified;

  MfaStatusBuilder() {
    MfaStatus._defaults(this);
  }

  MfaStatusBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enrolled = $v.enrolled;
      _required_ = $v.required_;
      _verified = $v.verified;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MfaStatus other) {
    _$v = other as _$MfaStatus;
  }

  @override
  void update(void Function(MfaStatusBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MfaStatus build() => _build();

  _$MfaStatus _build() {
    final _$result = _$v ??
        _$MfaStatus._(
          enrolled: BuiltValueNullFieldError.checkNotNull(
              enrolled, r'MfaStatus', 'enrolled'),
          required_: BuiltValueNullFieldError.checkNotNull(
              required_, r'MfaStatus', 'required_'),
          verified: BuiltValueNullFieldError.checkNotNull(
              verified, r'MfaStatus', 'verified'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
