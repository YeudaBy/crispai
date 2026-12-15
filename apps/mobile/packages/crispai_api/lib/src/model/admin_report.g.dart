// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminReport extends AdminReport {
  @override
  final String id;
  @override
  final ReportedContent target;
  @override
  final ReportReason reason;
  @override
  final String? details;
  @override
  final bool urgent;
  @override
  final ReportStatus status;
  @override
  final UserSummary? reporter;
  @override
  final UserSummary? assignee;
  @override
  final String? resolutionNote;
  @override
  final DateTime? resolvedAt;
  @override
  final DateTime createdAt;
  @override
  final int openReportsOnTarget;

  factory _$AdminReport([void Function(AdminReportBuilder)? updates]) =>
      (AdminReportBuilder()..update(updates))._build();

  _$AdminReport._(
      {required this.id,
      required this.target,
      required this.reason,
      this.details,
      required this.urgent,
      required this.status,
      this.reporter,
      this.assignee,
      this.resolutionNote,
      this.resolvedAt,
      required this.createdAt,
      required this.openReportsOnTarget})
      : super._();
  @override
  AdminReport rebuild(void Function(AdminReportBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminReportBuilder toBuilder() => AdminReportBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminReport &&
        id == other.id &&
        target == other.target &&
        reason == other.reason &&
        details == other.details &&
        urgent == other.urgent &&
        status == other.status &&
        reporter == other.reporter &&
        assignee == other.assignee &&
        resolutionNote == other.resolutionNote &&
        resolvedAt == other.resolvedAt &&
        createdAt == other.createdAt &&
        openReportsOnTarget == other.openReportsOnTarget;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, target.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, details.hashCode);
    _$hash = $jc(_$hash, urgent.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, reporter.hashCode);
    _$hash = $jc(_$hash, assignee.hashCode);
    _$hash = $jc(_$hash, resolutionNote.hashCode);
    _$hash = $jc(_$hash, resolvedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, openReportsOnTarget.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminReport')
          ..add('id', id)
          ..add('target', target)
          ..add('reason', reason)
          ..add('details', details)
          ..add('urgent', urgent)
          ..add('status', status)
          ..add('reporter', reporter)
          ..add('assignee', assignee)
          ..add('resolutionNote', resolutionNote)
          ..add('resolvedAt', resolvedAt)
          ..add('createdAt', createdAt)
          ..add('openReportsOnTarget', openReportsOnTarget))
        .toString();
  }
}

class AdminReportBuilder implements Builder<AdminReport, AdminReportBuilder> {
  _$AdminReport? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ReportedContentBuilder? _target;
  ReportedContentBuilder get target =>
      _$this._target ??= ReportedContentBuilder();
  set target(ReportedContentBuilder? target) => _$this._target = target;

  ReportReason? _reason;
  ReportReason? get reason => _$this._reason;
  set reason(ReportReason? reason) => _$this._reason = reason;

  String? _details;
  String? get details => _$this._details;
  set details(String? details) => _$this._details = details;

  bool? _urgent;
  bool? get urgent => _$this._urgent;
  set urgent(bool? urgent) => _$this._urgent = urgent;

  ReportStatus? _status;
  ReportStatus? get status => _$this._status;
  set status(ReportStatus? status) => _$this._status = status;

  UserSummaryBuilder? _reporter;
  UserSummaryBuilder get reporter => _$this._reporter ??= UserSummaryBuilder();
  set reporter(UserSummaryBuilder? reporter) => _$this._reporter = reporter;

  UserSummaryBuilder? _assignee;
  UserSummaryBuilder get assignee => _$this._assignee ??= UserSummaryBuilder();
  set assignee(UserSummaryBuilder? assignee) => _$this._assignee = assignee;

  String? _resolutionNote;
  String? get resolutionNote => _$this._resolutionNote;
  set resolutionNote(String? resolutionNote) =>
      _$this._resolutionNote = resolutionNote;

  DateTime? _resolvedAt;
  DateTime? get resolvedAt => _$this._resolvedAt;
  set resolvedAt(DateTime? resolvedAt) => _$this._resolvedAt = resolvedAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  int? _openReportsOnTarget;
  int? get openReportsOnTarget => _$this._openReportsOnTarget;
  set openReportsOnTarget(int? openReportsOnTarget) =>
      _$this._openReportsOnTarget = openReportsOnTarget;

  AdminReportBuilder() {
    AdminReport._defaults(this);
  }

  AdminReportBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _target = $v.target.toBuilder();
      _reason = $v.reason;
      _details = $v.details;
      _urgent = $v.urgent;
      _status = $v.status;
      _reporter = $v.reporter?.toBuilder();
      _assignee = $v.assignee?.toBuilder();
      _resolutionNote = $v.resolutionNote;
      _resolvedAt = $v.resolvedAt;
      _createdAt = $v.createdAt;
      _openReportsOnTarget = $v.openReportsOnTarget;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminReport other) {
    _$v = other as _$AdminReport;
  }

  @override
  void update(void Function(AdminReportBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminReport build() => _build();

  _$AdminReport _build() {
    _$AdminReport _$result;
    try {
      _$result = _$v ??
          _$AdminReport._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'AdminReport', 'id'),
            target: target.build(),
            reason: BuiltValueNullFieldError.checkNotNull(
                reason, r'AdminReport', 'reason'),
            details: details,
            urgent: BuiltValueNullFieldError.checkNotNull(
                urgent, r'AdminReport', 'urgent'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'AdminReport', 'status'),
            reporter: _reporter?.build(),
            assignee: _assignee?.build(),
            resolutionNote: resolutionNote,
            resolvedAt: resolvedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AdminReport', 'createdAt'),
            openReportsOnTarget: BuiltValueNullFieldError.checkNotNull(
                openReportsOnTarget, r'AdminReport', 'openReportsOnTarget'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'target';
        target.build();

        _$failedField = 'reporter';
        _reporter?.build();
        _$failedField = 'assignee';
        _assignee?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminReport', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
