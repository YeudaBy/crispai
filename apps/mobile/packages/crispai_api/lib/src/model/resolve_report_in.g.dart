// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resolve_report_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ResolveReportIn extends ResolveReportIn {
  @override
  final ResolveAction action;
  @override
  final String note;

  factory _$ResolveReportIn([void Function(ResolveReportInBuilder)? updates]) =>
      (ResolveReportInBuilder()..update(updates))._build();

  _$ResolveReportIn._({required this.action, required this.note}) : super._();
  @override
  ResolveReportIn rebuild(void Function(ResolveReportInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ResolveReportInBuilder toBuilder() => ResolveReportInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ResolveReportIn &&
        action == other.action &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ResolveReportIn')
          ..add('action', action)
          ..add('note', note))
        .toString();
  }
}

class ResolveReportInBuilder
    implements Builder<ResolveReportIn, ResolveReportInBuilder> {
  _$ResolveReportIn? _$v;

  ResolveAction? _action;
  ResolveAction? get action => _$this._action;
  set action(ResolveAction? action) => _$this._action = action;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ResolveReportInBuilder() {
    ResolveReportIn._defaults(this);
  }

  ResolveReportInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ResolveReportIn other) {
    _$v = other as _$ResolveReportIn;
  }

  @override
  void update(void Function(ResolveReportInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ResolveReportIn build() => _build();

  _$ResolveReportIn _build() {
    final _$result = _$v ??
        _$ResolveReportIn._(
          action: BuiltValueNullFieldError.checkNotNull(
              action, r'ResolveReportIn', 'action'),
          note: BuiltValueNullFieldError.checkNotNull(
              note, r'ResolveReportIn', 'note'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
