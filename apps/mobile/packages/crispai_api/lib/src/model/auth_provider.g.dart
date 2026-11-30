// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_provider.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AuthProvider _$password = const AuthProvider._('password');
const AuthProvider _$google = const AuthProvider._('google');
const AuthProvider _$apple = const AuthProvider._('apple');

AuthProvider _$valueOf(String name) {
  switch (name) {
    case 'password':
      return _$password;
    case 'google':
      return _$google;
    case 'apple':
      return _$apple;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AuthProvider> _$values =
    BuiltSet<AuthProvider>(const <AuthProvider>[
  _$password,
  _$google,
  _$apple,
]);

class _$AuthProviderMeta {
  const _$AuthProviderMeta();
  AuthProvider get password => _$password;
  AuthProvider get google => _$google;
  AuthProvider get apple => _$apple;
  AuthProvider valueOf(String name) => _$valueOf(name);
  BuiltSet<AuthProvider> get values => _$values;
}

abstract class _$AuthProviderMixin {
  // ignore: non_constant_identifier_names
  _$AuthProviderMeta get AuthProvider => const _$AuthProviderMeta();
}

Serializer<AuthProvider> _$authProviderSerializer = _$AuthProviderSerializer();

class _$AuthProviderSerializer implements PrimitiveSerializer<AuthProvider> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'password': 'password',
    'google': 'google',
    'apple': 'apple',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'password': 'password',
    'google': 'google',
    'apple': 'apple',
  };

  @override
  final Iterable<Type> types = const <Type>[AuthProvider];
  @override
  final String wireName = 'AuthProvider';

  @override
  Object serialize(Serializers serializers, AuthProvider object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AuthProvider deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AuthProvider.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
