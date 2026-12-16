//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/difficulty.dart';
import 'package:crispai_api/src/model/visibility.dart';
import 'package:crispai_api/src/model/food_facts.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/media_ref.dart';
import 'package:crispai_api/src/model/stats.dart';
import 'package:crispai_api/src/model/recipe_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recipe_summary.g.dart';

/// RecipeSummary
///
/// Properties:
/// * [id] 
/// * [slug] 
/// * [title] 
/// * [description] 
/// * [cover] 
/// * [totalMinutes] 
/// * [difficulty] 
/// * [status] 
/// * [visibility] 
/// * [author] 
/// * [stats] 
/// * [food] 
/// * [publishedAt] 
/// * [updatedAt] 
@BuiltValue()
abstract class RecipeSummary implements Built<RecipeSummary, RecipeSummaryBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'slug')
  String get slug;

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'cover')
  MediaRef? get cover;

  @BuiltValueField(wireName: r'total_minutes')
  int? get totalMinutes;

  @BuiltValueField(wireName: r'difficulty')
  Difficulty? get difficulty;
  // enum difficultyEnum {  easy,  medium,  hard,  };

  @BuiltValueField(wireName: r'status')
  RecipeStatus get status;
  // enum statusEnum {  draft,  published,  archived,  };

  @BuiltValueField(wireName: r'visibility')
  Visibility get visibility;
  // enum visibilityEnum {  public,  unlisted,  private,  };

  @BuiltValueField(wireName: r'author')
  UserSummary get author;

  @BuiltValueField(wireName: r'stats')
  Stats get stats;

  @BuiltValueField(wireName: r'food')
  FoodFacts? get food;

  @BuiltValueField(wireName: r'published_at')
  DateTime? get publishedAt;

  @BuiltValueField(wireName: r'updated_at')
  DateTime get updatedAt;

  RecipeSummary._();

  factory RecipeSummary([void updates(RecipeSummaryBuilder b)]) = _$RecipeSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecipeSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecipeSummary> get serializer => _$RecipeSummarySerializer();
}

class _$RecipeSummarySerializer implements PrimitiveSerializer<RecipeSummary> {
  @override
  final Iterable<Type> types = const [RecipeSummary, _$RecipeSummary];

  @override
  final String wireName = r'RecipeSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecipeSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'slug';
    yield serializers.serialize(
      object.slug,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'description';
    yield object.description == null ? null : serializers.serialize(
      object.description,
      specifiedType: const FullType.nullable(String),
    );
    yield r'cover';
    yield object.cover == null ? null : serializers.serialize(
      object.cover,
      specifiedType: const FullType.nullable(MediaRef),
    );
    yield r'total_minutes';
    yield object.totalMinutes == null ? null : serializers.serialize(
      object.totalMinutes,
      specifiedType: const FullType.nullable(int),
    );
    yield r'difficulty';
    yield object.difficulty == null ? null : serializers.serialize(
      object.difficulty,
      specifiedType: const FullType.nullable(Difficulty),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(RecipeStatus),
    );
    yield r'visibility';
    yield serializers.serialize(
      object.visibility,
      specifiedType: const FullType(Visibility),
    );
    yield r'author';
    yield serializers.serialize(
      object.author,
      specifiedType: const FullType(UserSummary),
    );
    yield r'stats';
    yield serializers.serialize(
      object.stats,
      specifiedType: const FullType(Stats),
    );
    if (object.food != null) {
      yield r'food';
      yield serializers.serialize(
        object.food,
        specifiedType: const FullType(FoodFacts),
      );
    }
    yield r'published_at';
    yield object.publishedAt == null ? null : serializers.serialize(
      object.publishedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'updated_at';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecipeSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecipeSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'slug':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.slug = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
        case r'cover':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MediaRef),
          ) as MediaRef?;
          if (valueDes == null) continue;
          result.cover.replace(valueDes);
          break;
        case r'total_minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.totalMinutes = valueDes;
          break;
        case r'difficulty':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Difficulty),
          ) as Difficulty?;
          if (valueDes == null) continue;
          result.difficulty = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecipeStatus),
          ) as RecipeStatus;
          result.status = valueDes;
          break;
        case r'visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Visibility),
          ) as Visibility;
          result.visibility = valueDes;
          break;
        case r'author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserSummary),
          ) as UserSummary;
          result.author.replace(valueDes);
          break;
        case r'stats':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Stats),
          ) as Stats;
          result.stats.replace(valueDes);
          break;
        case r'food':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FoodFacts),
          ) as FoodFacts;
          result.food.replace(valueDes);
          break;
        case r'published_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.publishedAt = valueDes;
          break;
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecipeSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecipeSummaryBuilder();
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

