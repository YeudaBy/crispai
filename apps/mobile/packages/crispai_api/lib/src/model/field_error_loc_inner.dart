//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'field_error_loc_inner.g.dart';

/// FieldErrorLocInner
@BuiltValue()
abstract class FieldErrorLocInner implements Built<FieldErrorLocInner, FieldErrorLocInnerBuilder> {
  /// Any Of [String], [int]
  AnyOf get anyOf;

  FieldErrorLocInner._();

  factory FieldErrorLocInner([void updates(FieldErrorLocInnerBuilder b)]) = _$FieldErrorLocInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FieldErrorLocInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FieldErrorLocInner> get serializer => _$FieldErrorLocInnerSerializer();
}

class _$FieldErrorLocInnerSerializer implements PrimitiveSerializer<FieldErrorLocInner> {
  @override
  final Iterable<Type> types = const [FieldErrorLocInner, _$FieldErrorLocInner];

  @override
  final String wireName = r'FieldErrorLocInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FieldErrorLocInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    FieldErrorLocInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  FieldErrorLocInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FieldErrorLocInnerBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(String), FullType(int), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

