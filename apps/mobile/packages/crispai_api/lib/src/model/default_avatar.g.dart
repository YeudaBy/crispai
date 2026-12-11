// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'default_avatar.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DefaultAvatar _$pot = const DefaultAvatar._('pot');
const DefaultAvatar _$whisk = const DefaultAvatar._('whisk');
const DefaultAvatar _$rollingPin = const DefaultAvatar._('rollingPin');
const DefaultAvatar _$bread = const DefaultAvatar._('bread');
const DefaultAvatar _$cookie = const DefaultAvatar._('cookie');
const DefaultAvatar _$egg = const DefaultAvatar._('egg');
const DefaultAvatar _$mug = const DefaultAvatar._('mug');
const DefaultAvatar _$spoon = const DefaultAvatar._('spoon');
const DefaultAvatar _$cupcake = const DefaultAvatar._('cupcake');
const DefaultAvatar _$pan = const DefaultAvatar._('pan');

DefaultAvatar _$valueOf(String name) {
  switch (name) {
    case 'pot':
      return _$pot;
    case 'whisk':
      return _$whisk;
    case 'rollingPin':
      return _$rollingPin;
    case 'bread':
      return _$bread;
    case 'cookie':
      return _$cookie;
    case 'egg':
      return _$egg;
    case 'mug':
      return _$mug;
    case 'spoon':
      return _$spoon;
    case 'cupcake':
      return _$cupcake;
    case 'pan':
      return _$pan;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DefaultAvatar> _$values =
    BuiltSet<DefaultAvatar>(const <DefaultAvatar>[
  _$pot,
  _$whisk,
  _$rollingPin,
  _$bread,
  _$cookie,
  _$egg,
  _$mug,
  _$spoon,
  _$cupcake,
  _$pan,
]);

class _$DefaultAvatarMeta {
  const _$DefaultAvatarMeta();
  DefaultAvatar get pot => _$pot;
  DefaultAvatar get whisk => _$whisk;
  DefaultAvatar get rollingPin => _$rollingPin;
  DefaultAvatar get bread => _$bread;
  DefaultAvatar get cookie => _$cookie;
  DefaultAvatar get egg => _$egg;
  DefaultAvatar get mug => _$mug;
  DefaultAvatar get spoon => _$spoon;
  DefaultAvatar get cupcake => _$cupcake;
  DefaultAvatar get pan => _$pan;
  DefaultAvatar valueOf(String name) => _$valueOf(name);
  BuiltSet<DefaultAvatar> get values => _$values;
}

abstract class _$DefaultAvatarMixin {
  // ignore: non_constant_identifier_names
  _$DefaultAvatarMeta get DefaultAvatar => const _$DefaultAvatarMeta();
}

Serializer<DefaultAvatar> _$defaultAvatarSerializer =
    _$DefaultAvatarSerializer();

class _$DefaultAvatarSerializer implements PrimitiveSerializer<DefaultAvatar> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pot': 'pot',
    'whisk': 'whisk',
    'rollingPin': 'rolling_pin',
    'bread': 'bread',
    'cookie': 'cookie',
    'egg': 'egg',
    'mug': 'mug',
    'spoon': 'spoon',
    'cupcake': 'cupcake',
    'pan': 'pan',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'pot': 'pot',
    'whisk': 'whisk',
    'rolling_pin': 'rollingPin',
    'bread': 'bread',
    'cookie': 'cookie',
    'egg': 'egg',
    'mug': 'mug',
    'spoon': 'spoon',
    'cupcake': 'cupcake',
    'pan': 'pan',
  };

  @override
  final Iterable<Type> types = const <Type>[DefaultAvatar];
  @override
  final String wireName = 'DefaultAvatar';

  @override
  Object serialize(Serializers serializers, DefaultAvatar object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DefaultAvatar deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DefaultAvatar.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
