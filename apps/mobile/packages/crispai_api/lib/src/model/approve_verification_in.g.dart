// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_verification_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ApproveVerificationIn extends ApproveVerificationIn {
  @override
  final VerificationKind? kind;
  @override
  final String? note;

  factory _$ApproveVerificationIn(
          [void Function(ApproveVerificationInBuilder)? updates]) =>
      (ApproveVerificationInBuilder()..update(updates))._build();

  _$ApproveVerificationIn._({this.kind, this.note}) : super._();
  @override
  ApproveVerificationIn rebuild(
          void Function(ApproveVerificationInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ApproveVerificationInBuilder toBuilder() =>
      ApproveVerificationInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ApproveVerificationIn &&
        kind == other.kind &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ApproveVerificationIn')
          ..add('kind', kind)
          ..add('note', note))
        .toString();
  }
}

class ApproveVerificationInBuilder
    implements Builder<ApproveVerificationIn, ApproveVerificationInBuilder> {
  _$ApproveVerificationIn? _$v;

  VerificationKind? _kind;
  VerificationKind? get kind => _$this._kind;
  set kind(VerificationKind? kind) => _$this._kind = kind;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ApproveVerificationInBuilder() {
    ApproveVerificationIn._defaults(this);
  }

  ApproveVerificationInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ApproveVerificationIn other) {
    _$v = other as _$ApproveVerificationIn;
  }

  @override
  void update(void Function(ApproveVerificationInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ApproveVerificationIn build() => _build();

  _$ApproveVerificationIn _build() {
    final _$result = _$v ??
        _$ApproveVerificationIn._(
          kind: kind,
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
