//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'servings1.g.dart';

/// Servings1
@BuiltValue()
abstract class Servings1 implements Built<Servings1, Servings1Builder> {
  /// Any Of [String], [num]
  AnyOf get anyOf;

  Servings1._();

  factory Servings1([void updates(Servings1Builder b)]) = _$Servings1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(Servings1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Servings1> get serializer => _$Servings1Serializer();
}

class _$Servings1Serializer implements PrimitiveSerializer<Servings1> {
  @override
  final Iterable<Type> types = const [Servings1, _$Servings1];

  @override
  final String wireName = r'Servings1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Servings1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    Servings1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  Servings1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = Servings1Builder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(num), FullType.nullable(String), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

