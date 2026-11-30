// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_visibility.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CollectionVisibility _$private = const CollectionVisibility._('private');
const CollectionVisibility _$public = const CollectionVisibility._('public');

CollectionVisibility _$valueOf(String name) {
  switch (name) {
    case 'private':
      return _$private;
    case 'public':
      return _$public;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CollectionVisibility> _$values =
    BuiltSet<CollectionVisibility>(const <CollectionVisibility>[
  _$private,
  _$public,
]);

class _$CollectionVisibilityMeta {
  const _$CollectionVisibilityMeta();
  CollectionVisibility get private => _$private;
  CollectionVisibility get public => _$public;
  CollectionVisibility valueOf(String name) => _$valueOf(name);
  BuiltSet<CollectionVisibility> get values => _$values;
}

abstract class _$CollectionVisibilityMixin {
  // ignore: non_constant_identifier_names
  _$CollectionVisibilityMeta get CollectionVisibility =>
      const _$CollectionVisibilityMeta();
}

Serializer<CollectionVisibility> _$collectionVisibilitySerializer =
    _$CollectionVisibilitySerializer();

class _$CollectionVisibilitySerializer
    implements PrimitiveSerializer<CollectionVisibility> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'private': 'private',
    'public': 'public',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'private': 'private',
    'public': 'public',
  };

  @override
  final Iterable<Type> types = const <Type>[CollectionVisibility];
  @override
  final String wireName = 'CollectionVisibility';

  @override
  Object serialize(Serializers serializers, CollectionVisibility object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CollectionVisibility deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CollectionVisibility.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
