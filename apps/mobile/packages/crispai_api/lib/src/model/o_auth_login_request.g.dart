// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'o_auth_login_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OAuthLoginRequest extends OAuthLoginRequest {
  @override
  final String idToken;
  @override
  final String? nonce;
  @override
  final String? displayName;
  @override
  final String? locale;
  @override
  final ClientKind? client;

  factory _$OAuthLoginRequest(
          [void Function(OAuthLoginRequestBuilder)? updates]) =>
      (OAuthLoginRequestBuilder()..update(updates))._build();

  _$OAuthLoginRequest._(
      {required this.idToken,
      this.nonce,
      this.displayName,
      this.locale,
      this.client})
      : super._();
  @override
  OAuthLoginRequest rebuild(void Function(OAuthLoginRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OAuthLoginRequestBuilder toBuilder() =>
      OAuthLoginRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OAuthLoginRequest &&
        idToken == other.idToken &&
        nonce == other.nonce &&
        displayName == other.displayName &&
        locale == other.locale &&
        client == other.client;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idToken.hashCode);
    _$hash = $jc(_$hash, nonce.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, client.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OAuthLoginRequest')
          ..add('idToken', idToken)
          ..add('nonce', nonce)
          ..add('displayName', displayName)
          ..add('locale', locale)
          ..add('client', client))
        .toString();
  }
}

class OAuthLoginRequestBuilder
    implements Builder<OAuthLoginRequest, OAuthLoginRequestBuilder> {
  _$OAuthLoginRequest? _$v;

  String? _idToken;
  String? get idToken => _$this._idToken;
  set idToken(String? idToken) => _$this._idToken = idToken;

  String? _nonce;
  String? get nonce => _$this._nonce;
  set nonce(String? nonce) => _$this._nonce = nonce;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _locale;
  String? get locale => _$this._locale;
  set locale(String? locale) => _$this._locale = locale;

  ClientKind? _client;
  ClientKind? get client => _$this._client;
  set client(ClientKind? client) => _$this._client = client;

  OAuthLoginRequestBuilder() {
    OAuthLoginRequest._defaults(this);
  }

  OAuthLoginRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idToken = $v.idToken;
      _nonce = $v.nonce;
      _displayName = $v.displayName;
      _locale = $v.locale;
      _client = $v.client;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OAuthLoginRequest other) {
    _$v = other as _$OAuthLoginRequest;
  }

  @override
  void update(void Function(OAuthLoginRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OAuthLoginRequest build() => _build();

  _$OAuthLoginRequest _build() {
    final _$result = _$v ??
        _$OAuthLoginRequest._(
          idToken: BuiltValueNullFieldError.checkNotNull(
              idToken, r'OAuthLoginRequest', 'idToken'),
          nonce: nonce,
          displayName: displayName,
          locale: locale,
          client: client,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
