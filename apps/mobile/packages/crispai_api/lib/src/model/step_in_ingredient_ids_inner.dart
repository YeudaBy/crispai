//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'step_in_ingredient_ids_inner.g.dart';

/// An existing id, or a temporary `tmp_…` id for new items.
@BuiltValue()
abstract class StepInIngredientIdsInner implements Built<StepInIngredientIdsInner, StepInIngredientIdsInnerBuilder> {
  /// Any Of [String]
  AnyOf get anyOf;

  StepInIngredientIdsInner._();

  factory StepInIngredientIdsInner([void updates(StepInIngredientIdsInnerBuilder b)]) = _$StepInIngredientIdsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StepInIngredientIdsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StepInIngredientIdsInner> get serializer => _$StepInIngredientIdsInnerSerializer();
}

class _$StepInIngredientIdsInnerSerializer implements PrimitiveSerializer<StepInIngredientIdsInner> {
  @override
  final Iterable<Type> types = const [StepInIngredientIdsInner, _$StepInIngredientIdsInner];

  @override
  final String wireName = r'StepInIngredientIdsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StepInIngredientIdsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    StepInIngredientIdsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  StepInIngredientIdsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StepInIngredientIdsInnerBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(String), FullType(String), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

