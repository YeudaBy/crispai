// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SourceType _$original = const SourceType._('original');
const SourceType _$url = const SourceType._('url');
const SourceType _$book = const SourceType._('book');
const SourceType _$other = const SourceType._('other');

SourceType _$valueOf(String name) {
  switch (name) {
    case 'original':
      return _$original;
    case 'url':
      return _$url;
    case 'book':
      return _$book;
    case 'other':
      return _$other;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SourceType> _$values = BuiltSet<SourceType>(const <SourceType>[
  _$original,
  _$url,
  _$book,
  _$other,
]);

class _$SourceTypeMeta {
  const _$SourceTypeMeta();
  SourceType get original => _$original;
  SourceType get url => _$url;
  SourceType get book => _$book;
  SourceType get other => _$other;
  SourceType valueOf(String name) => _$valueOf(name);
  BuiltSet<SourceType> get values => _$values;
}

abstract class _$SourceTypeMixin {
  // ignore: non_constant_identifier_names
  _$SourceTypeMeta get SourceType => const _$SourceTypeMeta();
}

Serializer<SourceType> _$sourceTypeSerializer = _$SourceTypeSerializer();

class _$SourceTypeSerializer implements PrimitiveSerializer<SourceType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'original': 'original',
    'url': 'url',
    'book': 'book',
    'other': 'other',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'original': 'original',
    'url': 'url',
    'book': 'book',
    'other': 'other',
  };

  @override
  final Iterable<Type> types = const <Type>[SourceType];
  @override
  final String wireName = 'SourceType';

  @override
  Object serialize(Serializers serializers, SourceType object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SourceType deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SourceType.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
