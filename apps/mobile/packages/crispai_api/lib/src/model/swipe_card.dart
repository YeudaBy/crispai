//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/recipe_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'swipe_card.g.dart';

/// SwipeCard
///
/// Properties:
/// * [recipe] 
/// * [category] 
/// * [ingredients] - The first few ingredient lines, as written.
/// * [ingredientCount] 
/// * [stepCount] 
/// * [dietaryFlags] 
@BuiltValue()
abstract class SwipeCard implements Built<SwipeCard, SwipeCardBuilder> {
  @BuiltValueField(wireName: r'recipe')
  RecipeSummary get recipe;

  @BuiltValueField(wireName: r'category')
  String? get category;

  /// The first few ingredient lines, as written.
  @BuiltValueField(wireName: r'ingredients')
  BuiltList<String> get ingredients;

  @BuiltValueField(wireName: r'ingredient_count')
  int get ingredientCount;

  @BuiltValueField(wireName: r'step_count')
  int get stepCount;

  @BuiltValueField(wireName: r'dietary_flags')
  BuiltList<String> get dietaryFlags;

  SwipeCard._();

  factory SwipeCard([void updates(SwipeCardBuilder b)]) = _$SwipeCard;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SwipeCardBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SwipeCard> get serializer => _$SwipeCardSerializer();
}

class _$SwipeCardSerializer implements PrimitiveSerializer<SwipeCard> {
  @override
  final Iterable<Type> types = const [SwipeCard, _$SwipeCard];

  @override
  final String wireName = r'SwipeCard';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SwipeCard object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'recipe';
    yield serializers.serialize(
      object.recipe,
      specifiedType: const FullType(RecipeSummary),
    );
    yield r'category';
    yield object.category == null ? null : serializers.serialize(
      object.category,
      specifiedType: const FullType.nullable(String),
    );
    yield r'ingredients';
    yield serializers.serialize(
      object.ingredients,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'ingredient_count';
    yield serializers.serialize(
      object.ingredientCount,
      specifiedType: const FullType(int),
    );
    yield r'step_count';
    yield serializers.serialize(
      object.stepCount,
      specifiedType: const FullType(int),
    );
    yield r'dietary_flags';
    yield serializers.serialize(
      object.dietaryFlags,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SwipeCard object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SwipeCardBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'recipe':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecipeSummary),
          ) as RecipeSummary;
          result.recipe.replace(valueDes);
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'ingredients':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.ingredients.replace(valueDes);
          break;
        case r'ingredient_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ingredientCount = valueDes;
          break;
        case r'step_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.stepCount = valueDes;
          break;
        case r'dietary_flags':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.dietaryFlags.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SwipeCard deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SwipeCardBuilder();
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

