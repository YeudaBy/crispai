//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_match_out.g.dart';

/// IngredientMatchOut
///
/// Properties:
/// * [text] 
/// * [ingredient] 
/// * [confidence] 
@BuiltValue()
abstract class IngredientMatchOut implements Built<IngredientMatchOut, IngredientMatchOutBuilder> {
  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'ingredient')
  IngredientRef? get ingredient;

  @BuiltValueField(wireName: r'confidence')
  num? get confidence;

  IngredientMatchOut._();

  factory IngredientMatchOut([void updates(IngredientMatchOutBuilder b)]) = _$IngredientMatchOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientMatchOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientMatchOut> get serializer => _$IngredientMatchOutSerializer();
}

class _$IngredientMatchOutSerializer implements PrimitiveSerializer<IngredientMatchOut> {
  @override
  final Iterable<Type> types = const [IngredientMatchOut, _$IngredientMatchOut];

  @override
  final String wireName = r'IngredientMatchOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientMatchOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    yield r'ingredient';
    yield object.ingredient == null ? null : serializers.serialize(
      object.ingredient,
      specifiedType: const FullType.nullable(IngredientRef),
    );
    yield r'confidence';
    yield object.confidence == null ? null : serializers.serialize(
      object.confidence,
      specifiedType: const FullType.nullable(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientMatchOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientMatchOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'ingredient':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IngredientRef),
          ) as IngredientRef?;
          if (valueDes == null) continue;
          result.ingredient.replace(valueDes);
          break;
        case r'confidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.confidence = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientMatchOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientMatchOutBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

