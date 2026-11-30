//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'temperature_c.g.dart';

/// TemperatureC
@BuiltValue()
abstract class TemperatureC implements Built<TemperatureC, TemperatureCBuilder> {
  /// Any Of [String], [num]
  AnyOf get anyOf;

  TemperatureC._();

  factory TemperatureC([void updates(TemperatureCBuilder b)]) = _$TemperatureC;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TemperatureCBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TemperatureC> get serializer => _$TemperatureCSerializer();
}

class _$TemperatureCSerializer implements PrimitiveSerializer<TemperatureC> {
  @override
  final Iterable<Type> types = const [TemperatureC, _$TemperatureC];

  @override
  final String wireName = r'TemperatureC';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TemperatureC object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    TemperatureC object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  TemperatureC deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TemperatureCBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(num), FullType(String), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

