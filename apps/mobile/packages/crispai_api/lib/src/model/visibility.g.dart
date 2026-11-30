// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visibility.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Visibility _$public = const Visibility._('public');
const Visibility _$unlisted = const Visibility._('unlisted');
const Visibility _$private = const Visibility._('private');

Visibility _$valueOf(String name) {
  switch (name) {
    case 'public':
      return _$public;
    case 'unlisted':
      return _$unlisted;
    case 'private':
      return _$private;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Visibility> _$values = BuiltSet<Visibility>(const <Visibility>[
  _$public,
  _$unlisted,
  _$private,
]);

class _$VisibilityMeta {
  const _$VisibilityMeta();
  Visibility get public => _$public;
  Visibility get unlisted => _$unlisted;
  Visibility get private => _$private;
  Visibility valueOf(String name) => _$valueOf(name);
  BuiltSet<Visibility> get values => _$values;
}

abstract class _$VisibilityMixin {
  // ignore: non_constant_identifier_names
  _$VisibilityMeta get Visibility => const _$VisibilityMeta();
}

Serializer<Visibility> _$visibilitySerializer = _$VisibilitySerializer();

class _$VisibilitySerializer implements PrimitiveSerializer<Visibility> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'public': 'public',
    'unlisted': 'unlisted',
    'private': 'private',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'public': 'public',
    'unlisted': 'unlisted',
    'private': 'private',
  };

  @override
  final Iterable<Type> types = const <Type>[Visibility];
  @override
  final String wireName = 'Visibility';

  @override
  Object serialize(Serializers serializers, Visibility object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Visibility deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Visibility.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
