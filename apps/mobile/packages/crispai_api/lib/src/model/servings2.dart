//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'servings2.g.dart';

/// Servings2
@BuiltValue()
abstract class Servings2 implements Built<Servings2, Servings2Builder> {
  /// Any Of [String], [num]
  AnyOf get anyOf;

  Servings2._();

  factory Servings2([void updates(Servings2Builder b)]) = _$Servings2;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(Servings2Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Servings2> get serializer => _$Servings2Serializer();
}

class _$Servings2Serializer implements PrimitiveSerializer<Servings2> {
  @override
  final Iterable<Type> types = const [Servings2, _$Servings2];

  @override
  final String wireName = r'Servings2';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Servings2 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    Servings2 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  Servings2 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = Servings2Builder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(num), FullType(String), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

