//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'ingredient_line_in_id.g.dart';

/// An existing id, or a temporary `tmp_…` id for new items.
@BuiltValue()
abstract class IngredientLineInId implements Built<IngredientLineInId, IngredientLineInIdBuilder> {
  /// Any Of [String]
  AnyOf get anyOf;

  IngredientLineInId._();

  factory IngredientLineInId([void updates(IngredientLineInIdBuilder b)]) = _$IngredientLineInId;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientLineInIdBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientLineInId> get serializer => _$IngredientLineInIdSerializer();
}

class _$IngredientLineInIdSerializer implements PrimitiveSerializer<IngredientLineInId> {
  @override
  final Iterable<Type> types = const [IngredientLineInId, _$IngredientLineInId];

  @override
  final String wireName = r'IngredientLineInId';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientLineInId object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientLineInId object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  IngredientLineInId deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientLineInIdBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(String), FullType(String), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

