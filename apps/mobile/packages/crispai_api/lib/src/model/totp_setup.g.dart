// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'totp_setup.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TotpSetup extends TotpSetup {
  @override
  final String secret;
  @override
  final String otpauthUri;

  factory _$TotpSetup([void Function(TotpSetupBuilder)? updates]) =>
      (TotpSetupBuilder()..update(updates))._build();

  _$TotpSetup._({required this.secret, required this.otpauthUri}) : super._();
  @override
  TotpSetup rebuild(void Function(TotpSetupBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TotpSetupBuilder toBuilder() => TotpSetupBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TotpSetup &&
        secret == other.secret &&
        otpauthUri == other.otpauthUri;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, secret.hashCode);
    _$hash = $jc(_$hash, otpauthUri.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TotpSetup')
          ..add('secret', secret)
          ..add('otpauthUri', otpauthUri))
        .toString();
  }
}

class TotpSetupBuilder implements Builder<TotpSetup, TotpSetupBuilder> {
  _$TotpSetup? _$v;

  String? _secret;
  String? get secret => _$this._secret;
  set secret(String? secret) => _$this._secret = secret;

  String? _otpauthUri;
  String? get otpauthUri => _$this._otpauthUri;
  set otpauthUri(String? otpauthUri) => _$this._otpauthUri = otpauthUri;

  TotpSetupBuilder() {
    TotpSetup._defaults(this);
  }

  TotpSetupBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _secret = $v.secret;
      _otpauthUri = $v.otpauthUri;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TotpSetup other) {
    _$v = other as _$TotpSetup;
  }

  @override
  void update(void Function(TotpSetupBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TotpSetup build() => _build();

  _$TotpSetup _build() {
    final _$result = _$v ??
        _$TotpSetup._(
          secret: BuiltValueNullFieldError.checkNotNull(
              secret, r'TotpSetup', 'secret'),
          otpauthUri: BuiltValueNullFieldError.checkNotNull(
              otpauthUri, r'TotpSetup', 'otpauthUri'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
