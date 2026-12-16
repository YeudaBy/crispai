// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revoke_verification_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RevokeVerificationIn extends RevokeVerificationIn {
  @override
  final String note;

  factory _$RevokeVerificationIn(
          [void Function(RevokeVerificationInBuilder)? updates]) =>
      (RevokeVerificationInBuilder()..update(updates))._build();

  _$RevokeVerificationIn._({required this.note}) : super._();
  @override
  RevokeVerificationIn rebuild(
          void Function(RevokeVerificationInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RevokeVerificationInBuilder toBuilder() =>
      RevokeVerificationInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RevokeVerificationIn && note == other.note;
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
    return (newBuiltValueToStringHelper(r'RevokeVerificationIn')
          ..add('note', note))
        .toString();
  }
}

class RevokeVerificationInBuilder
    implements Builder<RevokeVerificationIn, RevokeVerificationInBuilder> {
  _$RevokeVerificationIn? _$v;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  RevokeVerificationInBuilder() {
    RevokeVerificationIn._defaults(this);
  }

  RevokeVerificationInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RevokeVerificationIn other) {
    _$v = other as _$RevokeVerificationIn;
  }

  @override
  void update(void Function(RevokeVerificationInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RevokeVerificationIn build() => _build();

  _$RevokeVerificationIn _build() {
    final _$result = _$v ??
        _$RevokeVerificationIn._(
          note: BuiltValueNullFieldError.checkNotNull(
              note, r'RevokeVerificationIn', 'note'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
