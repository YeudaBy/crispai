// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reject_verification_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RejectVerificationIn extends RejectVerificationIn {
  @override
  final String note;

  factory _$RejectVerificationIn(
          [void Function(RejectVerificationInBuilder)? updates]) =>
      (RejectVerificationInBuilder()..update(updates))._build();

  _$RejectVerificationIn._({required this.note}) : super._();
  @override
  RejectVerificationIn rebuild(
          void Function(RejectVerificationInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RejectVerificationInBuilder toBuilder() =>
      RejectVerificationInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RejectVerificationIn && note == other.note;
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
    return (newBuiltValueToStringHelper(r'RejectVerificationIn')
          ..add('note', note))
        .toString();
  }
}

class RejectVerificationInBuilder
    implements Builder<RejectVerificationIn, RejectVerificationInBuilder> {
  _$RejectVerificationIn? _$v;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  RejectVerificationInBuilder() {
    RejectVerificationIn._defaults(this);
  }

  RejectVerificationInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RejectVerificationIn other) {
    _$v = other as _$RejectVerificationIn;
  }

  @override
  void update(void Function(RejectVerificationInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RejectVerificationIn build() => _build();

  _$RejectVerificationIn _build() {
    final _$result = _$v ??
        _$RejectVerificationIn._(
          note: BuiltValueNullFieldError.checkNotNull(
              note, r'RejectVerificationIn', 'note'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
