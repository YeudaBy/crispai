// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'measurement_system.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MeasurementSystem _$metric = const MeasurementSystem._('metric');
const MeasurementSystem _$imperial = const MeasurementSystem._('imperial');

MeasurementSystem _$valueOf(String name) {
  switch (name) {
    case 'metric':
      return _$metric;
    case 'imperial':
      return _$imperial;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeasurementSystem> _$values =
    BuiltSet<MeasurementSystem>(const <MeasurementSystem>[
  _$metric,
  _$imperial,
]);

class _$MeasurementSystemMeta {
  const _$MeasurementSystemMeta();
  MeasurementSystem get metric => _$metric;
  MeasurementSystem get imperial => _$imperial;
  MeasurementSystem valueOf(String name) => _$valueOf(name);
  BuiltSet<MeasurementSystem> get values => _$values;
}

abstract class _$MeasurementSystemMixin {
  // ignore: non_constant_identifier_names
  _$MeasurementSystemMeta get MeasurementSystem =>
      const _$MeasurementSystemMeta();
}

Serializer<MeasurementSystem> _$measurementSystemSerializer =
    _$MeasurementSystemSerializer();

class _$MeasurementSystemSerializer
    implements PrimitiveSerializer<MeasurementSystem> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'metric': 'metric',
    'imperial': 'imperial',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'metric': 'metric',
    'imperial': 'imperial',
  };

  @override
  final Iterable<Type> types = const <Type>[MeasurementSystem];
  @override
  final String wireName = 'MeasurementSystem';

  @override
  Object serialize(Serializers serializers, MeasurementSystem object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeasurementSystem deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeasurementSystem.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
