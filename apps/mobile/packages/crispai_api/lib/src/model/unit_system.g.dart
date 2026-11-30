// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_system.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UnitSystem _$metric = const UnitSystem._('metric');
const UnitSystem _$imperial = const UnitSystem._('imperial');
const UnitSystem _$both = const UnitSystem._('both');

UnitSystem _$valueOf(String name) {
  switch (name) {
    case 'metric':
      return _$metric;
    case 'imperial':
      return _$imperial;
    case 'both':
      return _$both;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UnitSystem> _$values = BuiltSet<UnitSystem>(const <UnitSystem>[
  _$metric,
  _$imperial,
  _$both,
]);

class _$UnitSystemMeta {
  const _$UnitSystemMeta();
  UnitSystem get metric => _$metric;
  UnitSystem get imperial => _$imperial;
  UnitSystem get both => _$both;
  UnitSystem valueOf(String name) => _$valueOf(name);
  BuiltSet<UnitSystem> get values => _$values;
}

abstract class _$UnitSystemMixin {
  // ignore: non_constant_identifier_names
  _$UnitSystemMeta get UnitSystem => const _$UnitSystemMeta();
}

Serializer<UnitSystem> _$unitSystemSerializer = _$UnitSystemSerializer();

class _$UnitSystemSerializer implements PrimitiveSerializer<UnitSystem> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'metric': 'metric',
    'imperial': 'imperial',
    'both': 'both',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'metric': 'metric',
    'imperial': 'imperial',
    'both': 'both',
  };

  @override
  final Iterable<Type> types = const <Type>[UnitSystem];
  @override
  final String wireName = 'UnitSystem';

  @override
  Object serialize(Serializers serializers, UnitSystem object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UnitSystem deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UnitSystem.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
