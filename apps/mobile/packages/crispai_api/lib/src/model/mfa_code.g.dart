// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_code.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MfaCode extends MfaCode {
  @override
  final String code;

  factory _$MfaCode([void Function(MfaCodeBuilder)? updates]) =>
      (MfaCodeBuilder()..update(updates))._build();

  _$MfaCode._({required this.code}) : super._();
  @override
  MfaCode rebuild(void Function(MfaCodeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MfaCodeBuilder toBuilder() => MfaCodeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MfaCode && code == other.code;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MfaCode')..add('code', code))
        .toString();
  }
}

class MfaCodeBuilder implements Builder<MfaCode, MfaCodeBuilder> {
  _$MfaCode? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  MfaCodeBuilder() {
    MfaCode._defaults(this);
  }

  MfaCodeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MfaCode other) {
    _$v = other as _$MfaCode;
  }

  @override
  void update(void Function(MfaCodeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MfaCode build() => _build();

  _$MfaCode _build() {
    final _$result = _$v ??
        _$MfaCode._(
          code: BuiltValueNullFieldError.checkNotNull(code, r'MfaCode', 'code'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
