// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AuthResultTokenTypeEnum _$authResultTokenTypeEnum_bearer =
    const AuthResultTokenTypeEnum._('bearer');

AuthResultTokenTypeEnum _$authResultTokenTypeEnumValueOf(String name) {
  switch (name) {
    case 'bearer':
      return _$authResultTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AuthResultTokenTypeEnum> _$authResultTokenTypeEnumValues =
    BuiltSet<AuthResultTokenTypeEnum>(const <AuthResultTokenTypeEnum>[
  _$authResultTokenTypeEnum_bearer,
]);

Serializer<AuthResultTokenTypeEnum> _$authResultTokenTypeEnumSerializer =
    _$AuthResultTokenTypeEnumSerializer();

class _$AuthResultTokenTypeEnumSerializer
    implements PrimitiveSerializer<AuthResultTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[AuthResultTokenTypeEnum];
  @override
  final String wireName = 'AuthResultTokenTypeEnum';

  @override
  Object serialize(Serializers serializers, AuthResultTokenTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AuthResultTokenTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AuthResultTokenTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AuthResult extends AuthResult {
  @override
  final AuthResultTokenTypeEnum? tokenType;
  @override
  final String accessToken;
  @override
  final int expiresIn;
  @override
  final String refreshToken;
  @override
  final DateTime refreshExpiresAt;
  @override
  final Me user;
  @override
  final bool? isNewUser;

  factory _$AuthResult([void Function(AuthResultBuilder)? updates]) =>
      (AuthResultBuilder()..update(updates))._build();

  _$AuthResult._(
      {this.tokenType,
      required this.accessToken,
      required this.expiresIn,
      required this.refreshToken,
      required this.refreshExpiresAt,
      required this.user,
      this.isNewUser})
      : super._();
  @override
  AuthResult rebuild(void Function(AuthResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AuthResultBuilder toBuilder() => AuthResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuthResult &&
        tokenType == other.tokenType &&
        accessToken == other.accessToken &&
        expiresIn == other.expiresIn &&
        refreshToken == other.refreshToken &&
        refreshExpiresAt == other.refreshExpiresAt &&
        user == other.user &&
        isNewUser == other.isNewUser;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, expiresIn.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jc(_$hash, refreshExpiresAt.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jc(_$hash, isNewUser.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuthResult')
          ..add('tokenType', tokenType)
          ..add('accessToken', accessToken)
          ..add('expiresIn', expiresIn)
          ..add('refreshToken', refreshToken)
          ..add('refreshExpiresAt', refreshExpiresAt)
          ..add('user', user)
          ..add('isNewUser', isNewUser))
        .toString();
  }
}

class AuthResultBuilder implements Builder<AuthResult, AuthResultBuilder> {
  _$AuthResult? _$v;

  AuthResultTokenTypeEnum? _tokenType;
  AuthResultTokenTypeEnum? get tokenType => _$this._tokenType;
  set tokenType(AuthResultTokenTypeEnum? tokenType) =>
      _$this._tokenType = tokenType;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  int? _expiresIn;
  int? get expiresIn => _$this._expiresIn;
  set expiresIn(int? expiresIn) => _$this._expiresIn = expiresIn;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  DateTime? _refreshExpiresAt;
  DateTime? get refreshExpiresAt => _$this._refreshExpiresAt;
  set refreshExpiresAt(DateTime? refreshExpiresAt) =>
      _$this._refreshExpiresAt = refreshExpiresAt;

  MeBuilder? _user;
  MeBuilder get user => _$this._user ??= MeBuilder();
  set user(MeBuilder? user) => _$this._user = user;

  bool? _isNewUser;
  bool? get isNewUser => _$this._isNewUser;
  set isNewUser(bool? isNewUser) => _$this._isNewUser = isNewUser;

  AuthResultBuilder() {
    AuthResult._defaults(this);
  }

  AuthResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tokenType = $v.tokenType;
      _accessToken = $v.accessToken;
      _expiresIn = $v.expiresIn;
      _refreshToken = $v.refreshToken;
      _refreshExpiresAt = $v.refreshExpiresAt;
      _user = $v.user.toBuilder();
      _isNewUser = $v.isNewUser;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuthResult other) {
    _$v = other as _$AuthResult;
  }

  @override
  void update(void Function(AuthResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuthResult build() => _build();

  _$AuthResult _build() {
    _$AuthResult _$result;
    try {
      _$result = _$v ??
          _$AuthResult._(
            tokenType: tokenType,
            accessToken: BuiltValueNullFieldError.checkNotNull(
                accessToken, r'AuthResult', 'accessToken'),
            expiresIn: BuiltValueNullFieldError.checkNotNull(
                expiresIn, r'AuthResult', 'expiresIn'),
            refreshToken: BuiltValueNullFieldError.checkNotNull(
                refreshToken, r'AuthResult', 'refreshToken'),
            refreshExpiresAt: BuiltValueNullFieldError.checkNotNull(
                refreshExpiresAt, r'AuthResult', 'refreshExpiresAt'),
            user: user.build(),
            isNewUser: isNewUser,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AuthResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
