// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportOut extends ReportOut {
  @override
  final String id;
  @override
  final String status;
  @override
  final DateTime createdAt;

  factory _$ReportOut([void Function(ReportOutBuilder)? updates]) =>
      (ReportOutBuilder()..update(updates))._build();

  _$ReportOut._(
      {required this.id, required this.status, required this.createdAt})
      : super._();
  @override
  ReportOut rebuild(void Function(ReportOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportOutBuilder toBuilder() => ReportOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportOut &&
        id == other.id &&
        status == other.status &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportOut')
          ..add('id', id)
          ..add('status', status)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class ReportOutBuilder implements Builder<ReportOut, ReportOutBuilder> {
  _$ReportOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ReportOutBuilder() {
    ReportOut._defaults(this);
  }

  ReportOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _status = $v.status;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportOut other) {
    _$v = other as _$ReportOut;
  }

  @override
  void update(void Function(ReportOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportOut build() => _build();

  _$ReportOut _build() {
    final _$result = _$v ??
        _$ReportOut._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'ReportOut', 'id'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'ReportOut', 'status'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'ReportOut', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
