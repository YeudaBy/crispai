// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dismiss_report_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DismissReportIn extends DismissReportIn {
  @override
  final String? note;

  factory _$DismissReportIn([void Function(DismissReportInBuilder)? updates]) =>
      (DismissReportInBuilder()..update(updates))._build();

  _$DismissReportIn._({this.note}) : super._();
  @override
  DismissReportIn rebuild(void Function(DismissReportInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DismissReportInBuilder toBuilder() => DismissReportInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DismissReportIn && note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DismissReportIn')..add('note', note))
        .toString();
  }
}

class DismissReportInBuilder
    implements Builder<DismissReportIn, DismissReportInBuilder> {
  _$DismissReportIn? _$v;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  DismissReportInBuilder() {
    DismissReportIn._defaults(this);
  }

  DismissReportInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DismissReportIn other) {
    _$v = other as _$DismissReportIn;
  }

  @override
  void update(void Function(DismissReportInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DismissReportIn build() => _build();

  _$DismissReportIn _build() {
    final _$result = _$v ??
        _$DismissReportIn._(
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
