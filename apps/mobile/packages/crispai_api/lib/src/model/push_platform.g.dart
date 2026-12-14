// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_platform.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PushPlatform _$web = const PushPlatform._('web');
const PushPlatform _$android = const PushPlatform._('android');
const PushPlatform _$ios = const PushPlatform._('ios');

PushPlatform _$valueOf(String name) {
  switch (name) {
    case 'web':
      return _$web;
    case 'android':
      return _$android;
    case 'ios':
      return _$ios;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PushPlatform> _$values =
    BuiltSet<PushPlatform>(const <PushPlatform>[
  _$web,
  _$android,
  _$ios,
]);

class _$PushPlatformMeta {
  const _$PushPlatformMeta();
  PushPlatform get web => _$web;
  PushPlatform get android => _$android;
  PushPlatform get ios => _$ios;
  PushPlatform valueOf(String name) => _$valueOf(name);
  BuiltSet<PushPlatform> get values => _$values;
}

abstract class _$PushPlatformMixin {
  // ignore: non_constant_identifier_names
  _$PushPlatformMeta get PushPlatform => const _$PushPlatformMeta();
}

Serializer<PushPlatform> _$pushPlatformSerializer = _$PushPlatformSerializer();

class _$PushPlatformSerializer implements PrimitiveSerializer<PushPlatform> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'web': 'web',
    'android': 'android',
    'ios': 'ios',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'web': 'web',
    'android': 'android',
    'ios': 'ios',
  };

  @override
  final Iterable<Type> types = const <Type>[PushPlatform];
  @override
  final String wireName = 'PushPlatform';

  @override
  Object serialize(Serializers serializers, PushPlatform object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PushPlatform deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PushPlatform.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
