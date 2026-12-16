//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_section.dart';
import 'package:crispai_api/src/model/servings.dart';
import 'package:crispai_api/src/model/visibility.dart';
import 'package:crispai_api/src/model/equipment.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/media_ref.dart';
import 'package:crispai_api/src/model/stats.dart';
import 'package:crispai_api/src/model/times.dart';
import 'package:crispai_api/src/model/recipe_status.dart';
import 'package:crispai_api/src/model/recipe_link.dart';
import 'package:crispai_api/src/model/step_section.dart';
import 'package:crispai_api/src/model/difficulty.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/scaling.dart';
import 'package:crispai_api/src/model/food_facts.dart';
import 'package:crispai_api/src/model/taxonomy_ref.dart';
import 'package:crispai_api/src/model/model_source.dart';
import 'package:crispai_api/src/model/viewer_state.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recipe_save_result.g.dart';

/// RecipeSaveResult
///
/// Properties:
/// * [id] 
/// * [version] - Send as `If-Match` when saving.
/// * [slug] 
/// * [title] 
/// * [description] 
/// * [language] 
/// * [cover] 
/// * [gallery] 
/// * [servings] 
/// * [times] 
/// * [difficulty] 
/// * [cuisine] 
/// * [categories] 
/// * [tags] 
/// * [dietaryFlags] 
/// * [food] 
/// * [ingredientSections] 
/// * [stepSections] 
/// * [equipment] 
/// * [tips] 
/// * [links] 
/// * [source_] 
/// * [visibility] 
/// * [status] 
/// * [author] 
/// * [forkedFromId] 
/// * [stats] 
/// * [viewer] 
/// * [scaling] 
/// * [publishedAt] 
/// * [createdAt] 
/// * [updatedAt] 
/// * [idMap] - Temporary client ids mapped to the ids the server assigned.
@BuiltValue()
abstract class RecipeSaveResult implements Built<RecipeSaveResult, RecipeSaveResultBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Send as `If-Match` when saving.
  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'slug')
  String get slug;

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'language')
  String get language;

  @BuiltValueField(wireName: r'cover')
  MediaRef? get cover;

  @BuiltValueField(wireName: r'gallery')
  BuiltList<MediaRef> get gallery;

  @BuiltValueField(wireName: r'servings')
  Servings get servings;

  @BuiltValueField(wireName: r'times')
  Times get times;

  @BuiltValueField(wireName: r'difficulty')
  Difficulty? get difficulty;
  // enum difficultyEnum {  easy,  medium,  hard,  };

  @BuiltValueField(wireName: r'cuisine')
  TaxonomyRef? get cuisine;

  @BuiltValueField(wireName: r'categories')
  BuiltList<TaxonomyRef> get categories;

  @BuiltValueField(wireName: r'tags')
  BuiltList<String> get tags;

  @BuiltValueField(wireName: r'dietary_flags')
  BuiltList<String> get dietaryFlags;

  @BuiltValueField(wireName: r'food')
  FoodFacts? get food;

  @BuiltValueField(wireName: r'ingredient_sections')
  BuiltList<IngredientSection> get ingredientSections;

  @BuiltValueField(wireName: r'step_sections')
  BuiltList<StepSection> get stepSections;

  @BuiltValueField(wireName: r'equipment')
  BuiltList<Equipment> get equipment;

  @BuiltValueField(wireName: r'tips')
  String? get tips;

  @BuiltValueField(wireName: r'links')
  BuiltList<RecipeLink>? get links;

  @BuiltValueField(wireName: r'source')
  ModelSource get source_;

  @BuiltValueField(wireName: r'visibility')
  Visibility get visibility;
  // enum visibilityEnum {  public,  unlisted,  private,  };

  @BuiltValueField(wireName: r'status')
  RecipeStatus get status;
  // enum statusEnum {  draft,  published,  archived,  };

  @BuiltValueField(wireName: r'author')
  UserSummary get author;

  @BuiltValueField(wireName: r'forked_from_id')
  String? get forkedFromId;

  @BuiltValueField(wireName: r'stats')
  Stats get stats;

  @BuiltValueField(wireName: r'viewer')
  ViewerState get viewer;

  @BuiltValueField(wireName: r'scaling')
  Scaling? get scaling;

  @BuiltValueField(wireName: r'published_at')
  DateTime? get publishedAt;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updated_at')
  DateTime get updatedAt;

  /// Temporary client ids mapped to the ids the server assigned.
  @BuiltValueField(wireName: r'id_map')
  BuiltMap<String, String>? get idMap;

  RecipeSaveResult._();

  factory RecipeSaveResult([void updates(RecipeSaveResultBuilder b)]) = _$RecipeSaveResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecipeSaveResultBuilder b) => b
      ..links = ListBuilder()
      ..idMap = MapBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<RecipeSaveResult> get serializer => _$RecipeSaveResultSerializer();
}

class _$RecipeSaveResultSerializer implements PrimitiveSerializer<RecipeSaveResult> {
  @override
  final Iterable<Type> types = const [RecipeSaveResult, _$RecipeSaveResult];

  @override
  final String wireName = r'RecipeSaveResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecipeSaveResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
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
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(String),
    );
    yield r'cover';
    yield object.cover == null ? null : serializers.serialize(
      object.cover,
      specifiedType: const FullType.nullable(MediaRef),
    );
    yield r'gallery';
    yield serializers.serialize(
      object.gallery,
      specifiedType: const FullType(BuiltList, [FullType(MediaRef)]),
    );
    yield r'servings';
    yield serializers.serialize(
      object.servings,
      specifiedType: const FullType(Servings),
    );
    yield r'times';
    yield serializers.serialize(
      object.times,
      specifiedType: const FullType(Times),
    );
    yield r'difficulty';
    yield object.difficulty == null ? null : serializers.serialize(
      object.difficulty,
      specifiedType: const FullType.nullable(Difficulty),
    );
    yield r'cuisine';
    yield object.cuisine == null ? null : serializers.serialize(
      object.cuisine,
      specifiedType: const FullType.nullable(TaxonomyRef),
    );
    yield r'categories';
    yield serializers.serialize(
      object.categories,
      specifiedType: const FullType(BuiltList, [FullType(TaxonomyRef)]),
    );
    yield r'tags';
    yield serializers.serialize(
      object.tags,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'dietary_flags';
    yield serializers.serialize(
      object.dietaryFlags,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    if (object.food != null) {
      yield r'food';
      yield serializers.serialize(
        object.food,
        specifiedType: const FullType(FoodFacts),
      );
    }
    yield r'ingredient_sections';
    yield serializers.serialize(
      object.ingredientSections,
      specifiedType: const FullType(BuiltList, [FullType(IngredientSection)]),
    );
    yield r'step_sections';
    yield serializers.serialize(
      object.stepSections,
      specifiedType: const FullType(BuiltList, [FullType(StepSection)]),
    );
    yield r'equipment';
    yield serializers.serialize(
      object.equipment,
      specifiedType: const FullType(BuiltList, [FullType(Equipment)]),
    );
    yield r'tips';
    yield object.tips == null ? null : serializers.serialize(
      object.tips,
      specifiedType: const FullType.nullable(String),
    );
    if (object.links != null) {
      yield r'links';
      yield serializers.serialize(
        object.links,
        specifiedType: const FullType(BuiltList, [FullType(RecipeLink)]),
      );
    }
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(ModelSource),
    );
    yield r'visibility';
    yield serializers.serialize(
      object.visibility,
      specifiedType: const FullType(Visibility),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(RecipeStatus),
    );
    yield r'author';
    yield serializers.serialize(
      object.author,
      specifiedType: const FullType(UserSummary),
    );
    yield r'forked_from_id';
    yield object.forkedFromId == null ? null : serializers.serialize(
      object.forkedFromId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'stats';
    yield serializers.serialize(
      object.stats,
      specifiedType: const FullType(Stats),
    );
    yield r'viewer';
    yield serializers.serialize(
      object.viewer,
      specifiedType: const FullType(ViewerState),
    );
    if (object.scaling != null) {
      yield r'scaling';
      yield serializers.serialize(
        object.scaling,
        specifiedType: const FullType.nullable(Scaling),
      );
    }
    yield r'published_at';
    yield object.publishedAt == null ? null : serializers.serialize(
      object.publishedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'updated_at';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.idMap != null) {
      yield r'id_map';
      yield serializers.serialize(
        object.idMap,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RecipeSaveResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecipeSaveResultBuilder result,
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
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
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
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.language = valueDes;
          break;
        case r'cover':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MediaRef),
          ) as MediaRef?;
          if (valueDes == null) continue;
          result.cover.replace(valueDes);
          break;
        case r'gallery':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(MediaRef)]),
          ) as BuiltList<MediaRef>;
          result.gallery.replace(valueDes);
          break;
        case r'servings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Servings),
          ) as Servings;
          result.servings.replace(valueDes);
          break;
        case r'times':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Times),
          ) as Times;
          result.times.replace(valueDes);
          break;
        case r'difficulty':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Difficulty),
          ) as Difficulty?;
          if (valueDes == null) continue;
          result.difficulty = valueDes;
          break;
        case r'cuisine':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TaxonomyRef),
          ) as TaxonomyRef?;
          if (valueDes == null) continue;
          result.cuisine.replace(valueDes);
          break;
        case r'categories':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TaxonomyRef)]),
          ) as BuiltList<TaxonomyRef>;
          result.categories.replace(valueDes);
          break;
        case r'tags':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.tags.replace(valueDes);
          break;
        case r'dietary_flags':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.dietaryFlags.replace(valueDes);
          break;
        case r'food':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FoodFacts),
          ) as FoodFacts;
          result.food.replace(valueDes);
          break;
        case r'ingredient_sections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IngredientSection)]),
          ) as BuiltList<IngredientSection>;
          result.ingredientSections.replace(valueDes);
          break;
        case r'step_sections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StepSection)]),
          ) as BuiltList<StepSection>;
          result.stepSections.replace(valueDes);
          break;
        case r'equipment':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Equipment)]),
          ) as BuiltList<Equipment>;
          result.equipment.replace(valueDes);
          break;
        case r'tips':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.tips = valueDes;
          break;
        case r'links':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RecipeLink)]),
          ) as BuiltList<RecipeLink>;
          result.links.replace(valueDes);
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ModelSource),
          ) as ModelSource;
          result.source_.replace(valueDes);
          break;
        case r'visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Visibility),
          ) as Visibility;
          result.visibility = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecipeStatus),
          ) as RecipeStatus;
          result.status = valueDes;
          break;
        case r'author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserSummary),
          ) as UserSummary;
          result.author.replace(valueDes);
          break;
        case r'forked_from_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.forkedFromId = valueDes;
          break;
        case r'stats':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Stats),
          ) as Stats;
          result.stats.replace(valueDes);
          break;
        case r'viewer':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ViewerState),
          ) as ViewerState;
          result.viewer.replace(valueDes);
          break;
        case r'scaling':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Scaling),
          ) as Scaling?;
          if (valueDes == null) continue;
          result.scaling.replace(valueDes);
          break;
        case r'published_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.publishedAt = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        case r'id_map':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>;
          result.idMap.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecipeSaveResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecipeSaveResultBuilder();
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

