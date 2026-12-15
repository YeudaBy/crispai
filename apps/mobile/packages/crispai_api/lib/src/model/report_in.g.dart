// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportIn extends ReportIn {
  @override
  final ReportTarget targetType;
  @override
  final String targetId;
  @override
  final ReportReason reason;
  @override
  final String? details;
  @override
  final bool? urgent;

  factory _$ReportIn([void Function(ReportInBuilder)? updates]) =>
      (ReportInBuilder()..update(updates))._build();

  _$ReportIn._(
      {required this.targetType,
      required this.targetId,
      required this.reason,
      this.details,
      this.urgent})
      : super._();
  @override
  ReportIn rebuild(void Function(ReportInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportInBuilder toBuilder() => ReportInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportIn &&
        targetType == other.targetType &&
        targetId == other.targetId &&
        reason == other.reason &&
        details == other.details &&
        urgent == other.urgent;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, targetType.hashCode);
    _$hash = $jc(_$hash, targetId.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, details.hashCode);
    _$hash = $jc(_$hash, urgent.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportIn')
          ..add('targetType', targetType)
          ..add('targetId', targetId)
          ..add('reason', reason)
          ..add('details', details)
          ..add('urgent', urgent))
        .toString();
  }
}

class ReportInBuilder implements Builder<ReportIn, ReportInBuilder> {
  _$ReportIn? _$v;

  ReportTarget? _targetType;
  ReportTarget? get targetType => _$this._targetType;
  set targetType(ReportTarget? targetType) => _$this._targetType = targetType;

  String? _targetId;
  String? get targetId => _$this._targetId;
  set targetId(String? targetId) => _$this._targetId = targetId;

  ReportReason? _reason;
  ReportReason? get reason => _$this._reason;
  set reason(ReportReason? reason) => _$this._reason = reason;

  String? _details;
  String? get details => _$this._details;
  set details(String? details) => _$this._details = details;

  bool? _urgent;
  bool? get urgent => _$this._urgent;
  set urgent(bool? urgent) => _$this._urgent = urgent;

  ReportInBuilder() {
    ReportIn._defaults(this);
  }

  ReportInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _targetType = $v.targetType;
      _targetId = $v.targetId;
      _reason = $v.reason;
      _details = $v.details;
      _urgent = $v.urgent;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportIn other) {
    _$v = other as _$ReportIn;
  }

  @override
  void update(void Function(ReportInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportIn build() => _build();

  _$ReportIn _build() {
    final _$result = _$v ??
        _$ReportIn._(
          targetType: BuiltValueNullFieldError.checkNotNull(
              targetType, r'ReportIn', 'targetType'),
          targetId: BuiltValueNullFieldError.checkNotNull(
              targetId, r'ReportIn', 'targetId'),
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'ReportIn', 'reason'),
          details: details,
          urgent: urgent,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
