// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restore_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RestoreIn extends RestoreIn {
  @override
  final ReportTarget targetType;
  @override
  final String targetId;
  @override
  final String reason;

  factory _$RestoreIn([void Function(RestoreInBuilder)? updates]) =>
      (RestoreInBuilder()..update(updates))._build();

  _$RestoreIn._(
      {required this.targetType, required this.targetId, required this.reason})
      : super._();
  @override
  RestoreIn rebuild(void Function(RestoreInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RestoreInBuilder toBuilder() => RestoreInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RestoreIn &&
        targetType == other.targetType &&
        targetId == other.targetId &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, targetType.hashCode);
    _$hash = $jc(_$hash, targetId.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RestoreIn')
          ..add('targetType', targetType)
          ..add('targetId', targetId)
          ..add('reason', reason))
        .toString();
  }
}

class RestoreInBuilder implements Builder<RestoreIn, RestoreInBuilder> {
  _$RestoreIn? _$v;

  ReportTarget? _targetType;
  ReportTarget? get targetType => _$this._targetType;
  set targetType(ReportTarget? targetType) => _$this._targetType = targetType;

  String? _targetId;
  String? get targetId => _$this._targetId;
  set targetId(String? targetId) => _$this._targetId = targetId;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  RestoreInBuilder() {
    RestoreIn._defaults(this);
  }

  RestoreInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _targetType = $v.targetType;
      _targetId = $v.targetId;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RestoreIn other) {
    _$v = other as _$RestoreIn;
  }

  @override
  void update(void Function(RestoreInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RestoreIn build() => _build();

  _$RestoreIn _build() {
    final _$result = _$v ??
        _$RestoreIn._(
          targetType: BuiltValueNullFieldError.checkNotNull(
              targetType, r'RestoreIn', 'targetType'),
          targetId: BuiltValueNullFieldError.checkNotNull(
              targetId, r'RestoreIn', 'targetId'),
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'RestoreIn', 'reason'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
