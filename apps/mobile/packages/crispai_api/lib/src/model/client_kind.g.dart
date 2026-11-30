// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ClientKind _$web = const ClientKind._('web');
const ClientKind _$ios = const ClientKind._('ios');
const ClientKind _$android = const ClientKind._('android');
const ClientKind _$admin = const ClientKind._('admin');

ClientKind _$valueOf(String name) {
  switch (name) {
    case 'web':
      return _$web;
    case 'ios':
      return _$ios;
    case 'android':
      return _$android;
    case 'admin':
      return _$admin;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ClientKind> _$values = BuiltSet<ClientKind>(const <ClientKind>[
  _$web,
  _$ios,
  _$android,
  _$admin,
]);

class _$ClientKindMeta {
  const _$ClientKindMeta();
  ClientKind get web => _$web;
  ClientKind get ios => _$ios;
  ClientKind get android => _$android;
  ClientKind get admin => _$admin;
  ClientKind valueOf(String name) => _$valueOf(name);
  BuiltSet<ClientKind> get values => _$values;
}

abstract class _$ClientKindMixin {
  // ignore: non_constant_identifier_names
  _$ClientKindMeta get ClientKind => const _$ClientKindMeta();
}

Serializer<ClientKind> _$clientKindSerializer = _$ClientKindSerializer();

class _$ClientKindSerializer implements PrimitiveSerializer<ClientKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'web': 'web',
    'ios': 'ios',
    'android': 'android',
    'admin': 'admin',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'web': 'web',
    'ios': 'ios',
    'android': 'android',
    'admin': 'admin',
  };

  @override
  final Iterable<Type> types = const <Type>[ClientKind];
  @override
  final String wireName = 'ClientKind';

  @override
  Object serialize(Serializers serializers, ClientKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ClientKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ClientKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
