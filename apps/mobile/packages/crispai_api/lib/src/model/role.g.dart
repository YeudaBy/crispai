// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Role _$member = const Role._('member');
const Role _$moderator = const Role._('moderator');
const Role _$admin = const Role._('admin');
const Role _$superAdmin = const Role._('superAdmin');

Role _$valueOf(String name) {
  switch (name) {
    case 'member':
      return _$member;
    case 'moderator':
      return _$moderator;
    case 'admin':
      return _$admin;
    case 'superAdmin':
      return _$superAdmin;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Role> _$values = BuiltSet<Role>(const <Role>[
  _$member,
  _$moderator,
  _$admin,
  _$superAdmin,
]);

class _$RoleMeta {
  const _$RoleMeta();
  Role get member => _$member;
  Role get moderator => _$moderator;
  Role get admin => _$admin;
  Role get superAdmin => _$superAdmin;
  Role valueOf(String name) => _$valueOf(name);
  BuiltSet<Role> get values => _$values;
}

abstract class _$RoleMixin {
  // ignore: non_constant_identifier_names
  _$RoleMeta get Role => const _$RoleMeta();
}

Serializer<Role> _$roleSerializer = _$RoleSerializer();

class _$RoleSerializer implements PrimitiveSerializer<Role> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'member': 'member',
    'moderator': 'moderator',
    'admin': 'admin',
    'superAdmin': 'super_admin',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'member': 'member',
    'moderator': 'moderator',
    'admin': 'admin',
    'super_admin': 'superAdmin',
  };

  @override
  final Iterable<Type> types = const <Type>[Role];
  @override
  final String wireName = 'Role';

  @override
  Object serialize(Serializers serializers, Role object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Role deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Role.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
