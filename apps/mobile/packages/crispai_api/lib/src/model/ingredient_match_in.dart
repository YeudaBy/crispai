//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_match_in.g.dart';

/// IngredientMatchIn
///
/// Properties:
/// * [names] - Ingredient names, one per line.
@BuiltValue()
abstract class IngredientMatchIn implements Built<IngredientMatchIn, IngredientMatchInBuilder> {
  /// Ingredient names, one per line.
  @BuiltValueField(wireName: r'names')
  BuiltList<String> get names;

  IngredientMatchIn._();

  factory IngredientMatchIn([void updates(IngredientMatchInBuilder b)]) = _$IngredientMatchIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientMatchInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientMatchIn> get serializer => _$IngredientMatchInSerializer();
}

class _$IngredientMatchInSerializer implements PrimitiveSerializer<IngredientMatchIn> {
  @override
  final Iterable<Type> types = const [IngredientMatchIn, _$IngredientMatchIn];

  @override
  final String wireName = r'IngredientMatchIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientMatchIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'names';
    yield serializers.serialize(
      object.names,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientMatchIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientMatchInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'names':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.names.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientMatchIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientMatchInBuilder();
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

