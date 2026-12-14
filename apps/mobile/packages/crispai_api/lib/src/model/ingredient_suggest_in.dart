//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_suggest_in.g.dart';

/// A new ingredient an author wants to link a line to.
///
/// Properties:
/// * [name] 
/// * [category] 
@BuiltValue()
abstract class IngredientSuggestIn implements Built<IngredientSuggestIn, IngredientSuggestInBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'category')
  String? get category;

  IngredientSuggestIn._();

  factory IngredientSuggestIn([void updates(IngredientSuggestInBuilder b)]) = _$IngredientSuggestIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientSuggestInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientSuggestIn> get serializer => _$IngredientSuggestInSerializer();
}

class _$IngredientSuggestInSerializer implements PrimitiveSerializer<IngredientSuggestIn> {
  @override
  final Iterable<Type> types = const [IngredientSuggestIn, _$IngredientSuggestIn];

  @override
  final String wireName = r'IngredientSuggestIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientSuggestIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.category != null) {
      yield r'category';
      yield serializers.serialize(
        object.category,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientSuggestIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientSuggestInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientSuggestIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientSuggestInBuilder();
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

