// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dimension.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Dimension _$mass = const Dimension._('mass');
const Dimension _$volume = const Dimension._('volume');
const Dimension _$count = const Dimension._('count');
const Dimension _$other = const Dimension._('other');

Dimension _$valueOf(String name) {
  switch (name) {
    case 'mass':
      return _$mass;
    case 'volume':
      return _$volume;
    case 'count':
      return _$count;
    case 'other':
      return _$other;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Dimension> _$values = BuiltSet<Dimension>(const <Dimension>[
  _$mass,
  _$volume,
  _$count,
  _$other,
]);

class _$DimensionMeta {
  const _$DimensionMeta();
  Dimension get mass => _$mass;
  Dimension get volume => _$volume;
  Dimension get count => _$count;
  Dimension get other => _$other;
  Dimension valueOf(String name) => _$valueOf(name);
  BuiltSet<Dimension> get values => _$values;
}

abstract class _$DimensionMixin {
  // ignore: non_constant_identifier_names
  _$DimensionMeta get Dimension => const _$DimensionMeta();
}

Serializer<Dimension> _$dimensionSerializer = _$DimensionSerializer();

class _$DimensionSerializer implements PrimitiveSerializer<Dimension> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mass': 'mass',
    'volume': 'volume',
    'count': 'count',
    'other': 'other',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mass': 'mass',
    'volume': 'volume',
    'count': 'count',
    'other': 'other',
  };

  @override
  final Iterable<Type> types = const <Type>[Dimension];
  @override
  final String wireName = 'Dimension';

  @override
  Object serialize(Serializers serializers, Dimension object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Dimension deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Dimension.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
