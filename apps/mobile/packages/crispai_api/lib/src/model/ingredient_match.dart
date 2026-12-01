//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/recipe_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_match.g.dart';

/// IngredientMatch
///
/// Properties:
/// * [recipe] 
/// * [matched] - Which of your ingredients the recipe uses.
/// * [missingCount] - Required ingredient lines you did not list.
/// * [totalCount] - Required ingredient lines in the recipe.
@BuiltValue()
abstract class IngredientMatch implements Built<IngredientMatch, IngredientMatchBuilder> {
  @BuiltValueField(wireName: r'recipe')
  RecipeSummary get recipe;

  /// Which of your ingredients the recipe uses.
  @BuiltValueField(wireName: r'matched')
  BuiltList<String> get matched;

  /// Required ingredient lines you did not list.
  @BuiltValueField(wireName: r'missing_count')
  int get missingCount;

  /// Required ingredient lines in the recipe.
  @BuiltValueField(wireName: r'total_count')
  int get totalCount;

  IngredientMatch._();

  factory IngredientMatch([void updates(IngredientMatchBuilder b)]) = _$IngredientMatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientMatchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientMatch> get serializer => _$IngredientMatchSerializer();
}

class _$IngredientMatchSerializer implements PrimitiveSerializer<IngredientMatch> {
  @override
  final Iterable<Type> types = const [IngredientMatch, _$IngredientMatch];

  @override
  final String wireName = r'IngredientMatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientMatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'recipe';
    yield serializers.serialize(
      object.recipe,
      specifiedType: const FullType(RecipeSummary),
    );
    yield r'matched';
    yield serializers.serialize(
      object.matched,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'missing_count';
    yield serializers.serialize(
      object.missingCount,
      specifiedType: const FullType(int),
    );
    yield r'total_count';
    yield serializers.serialize(
      object.totalCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientMatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientMatchBuilder result,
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
        case r'matched':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.matched.replace(valueDes);
          break;
        case r'missing_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.missingCount = valueDes;
          break;
        case r'total_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientMatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientMatchBuilder();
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

