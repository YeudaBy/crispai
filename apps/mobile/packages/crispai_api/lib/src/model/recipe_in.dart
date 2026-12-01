//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/difficulty.dart';
import 'package:crispai_api/src/model/visibility.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/equipment_in.dart';
import 'package:crispai_api/src/model/step_section_in.dart';
import 'package:crispai_api/src/model/times_in.dart';
import 'package:crispai_api/src/model/servings_in.dart';
import 'package:crispai_api/src/model/ingredient_section_in.dart';
import 'package:crispai_api/src/model/source_in.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recipe_in.g.dart';

/// Full recipe document. `POST /recipes` and `PUT /recipes/{id}` both take this.
///
/// Properties:
/// * [title] 
/// * [description] 
/// * [language] 
/// * [coverMediaId] 
/// * [galleryMediaIds] 
/// * [servings] 
/// * [times] 
/// * [difficulty] 
/// * [cuisineId] 
/// * [categoryIds] 
/// * [tags] 
/// * [dietaryFlags] 
/// * [ingredientSections] 
/// * [stepSections] 
/// * [equipment] 
/// * [tips] 
/// * [links] - Posts or videos of this recipe (YouTube, TikTok, Instagram, Facebook…).
/// * [source_] 
/// * [visibility] 
@BuiltValue()
abstract class RecipeIn implements Built<RecipeIn, RecipeInBuilder> {
  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'language')
  RecipeInLanguageEnum? get language;
  // enum languageEnum {  en,  he,  };

  @BuiltValueField(wireName: r'cover_media_id')
  String? get coverMediaId;

  @BuiltValueField(wireName: r'gallery_media_ids')
  BuiltList<String>? get galleryMediaIds;

  @BuiltValueField(wireName: r'servings')
  ServingsIn? get servings;

  @BuiltValueField(wireName: r'times')
  TimesIn? get times;

  @BuiltValueField(wireName: r'difficulty')
  Difficulty? get difficulty;
  // enum difficultyEnum {  easy,  medium,  hard,  };

  @BuiltValueField(wireName: r'cuisine_id')
  String? get cuisineId;

  @BuiltValueField(wireName: r'category_ids')
  BuiltList<String>? get categoryIds;

  @BuiltValueField(wireName: r'tags')
  BuiltList<String>? get tags;

  @BuiltValueField(wireName: r'dietary_flags')
  BuiltList<String>? get dietaryFlags;

  @BuiltValueField(wireName: r'ingredient_sections')
  BuiltList<IngredientSectionIn>? get ingredientSections;

  @BuiltValueField(wireName: r'step_sections')
  BuiltList<StepSectionIn>? get stepSections;

  @BuiltValueField(wireName: r'equipment')
  BuiltList<EquipmentIn>? get equipment;

  @BuiltValueField(wireName: r'tips')
  String? get tips;

  /// Posts or videos of this recipe (YouTube, TikTok, Instagram, Facebook…).
  @BuiltValueField(wireName: r'links')
  BuiltList<String>? get links;

  @BuiltValueField(wireName: r'source')
  SourceIn? get source_;

  @BuiltValueField(wireName: r'visibility')
  Visibility? get visibility;
  // enum visibilityEnum {  public,  unlisted,  private,  };

  RecipeIn._();

  factory RecipeIn([void updates(RecipeInBuilder b)]) = _$RecipeIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecipeInBuilder b) => b
      ..language = RecipeInLanguageEnum.valueOf('he')
      ..galleryMediaIds = ListBuilder()
      ..categoryIds = ListBuilder()
      ..tags = ListBuilder()
      ..dietaryFlags = ListBuilder()
      ..ingredientSections = ListBuilder()
      ..stepSections = ListBuilder()
      ..equipment = ListBuilder()
      ..links = ListBuilder()
      ..visibility = Visibility.private;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecipeIn> get serializer => _$RecipeInSerializer();
}

class _$RecipeInSerializer implements PrimitiveSerializer<RecipeIn> {
  @override
  final Iterable<Type> types = const [RecipeIn, _$RecipeIn];

  @override
  final String wireName = r'RecipeIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecipeIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.language != null) {
      yield r'language';
      yield serializers.serialize(
        object.language,
        specifiedType: const FullType(RecipeInLanguageEnum),
      );
    }
    if (object.coverMediaId != null) {
      yield r'cover_media_id';
      yield serializers.serialize(
        object.coverMediaId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.galleryMediaIds != null) {
      yield r'gallery_media_ids';
      yield serializers.serialize(
        object.galleryMediaIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.servings != null) {
      yield r'servings';
      yield serializers.serialize(
        object.servings,
        specifiedType: const FullType(ServingsIn),
      );
    }
    if (object.times != null) {
      yield r'times';
      yield serializers.serialize(
        object.times,
        specifiedType: const FullType(TimesIn),
      );
    }
    if (object.difficulty != null) {
      yield r'difficulty';
      yield serializers.serialize(
        object.difficulty,
        specifiedType: const FullType.nullable(Difficulty),
      );
    }
    if (object.cuisineId != null) {
      yield r'cuisine_id';
      yield serializers.serialize(
        object.cuisineId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.categoryIds != null) {
      yield r'category_ids';
      yield serializers.serialize(
        object.categoryIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.tags != null) {
      yield r'tags';
      yield serializers.serialize(
        object.tags,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.dietaryFlags != null) {
      yield r'dietary_flags';
      yield serializers.serialize(
        object.dietaryFlags,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.ingredientSections != null) {
      yield r'ingredient_sections';
      yield serializers.serialize(
        object.ingredientSections,
        specifiedType: const FullType(BuiltList, [FullType(IngredientSectionIn)]),
      );
    }
    if (object.stepSections != null) {
      yield r'step_sections';
      yield serializers.serialize(
        object.stepSections,
        specifiedType: const FullType(BuiltList, [FullType(StepSectionIn)]),
      );
    }
    if (object.equipment != null) {
      yield r'equipment';
      yield serializers.serialize(
        object.equipment,
        specifiedType: const FullType(BuiltList, [FullType(EquipmentIn)]),
      );
    }
    if (object.tips != null) {
      yield r'tips';
      yield serializers.serialize(
        object.tips,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.links != null) {
      yield r'links';
      yield serializers.serialize(
        object.links,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.source_ != null) {
      yield r'source';
      yield serializers.serialize(
        object.source_,
        specifiedType: const FullType(SourceIn),
      );
    }
    if (object.visibility != null) {
      yield r'visibility';
      yield serializers.serialize(
        object.visibility,
        specifiedType: const FullType(Visibility),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RecipeIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecipeInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType(RecipeInLanguageEnum),
          ) as RecipeInLanguageEnum;
          result.language = valueDes;
          break;
        case r'cover_media_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.coverMediaId = valueDes;
          break;
        case r'gallery_media_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.galleryMediaIds.replace(valueDes);
          break;
        case r'servings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ServingsIn),
          ) as ServingsIn;
          result.servings.replace(valueDes);
          break;
        case r'times':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TimesIn),
          ) as TimesIn;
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
        case r'cuisine_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cuisineId = valueDes;
          break;
        case r'category_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.categoryIds.replace(valueDes);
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
        case r'ingredient_sections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IngredientSectionIn)]),
          ) as BuiltList<IngredientSectionIn>;
          result.ingredientSections.replace(valueDes);
          break;
        case r'step_sections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StepSectionIn)]),
          ) as BuiltList<StepSectionIn>;
          result.stepSections.replace(valueDes);
          break;
        case r'equipment':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EquipmentIn)]),
          ) as BuiltList<EquipmentIn>;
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
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.links.replace(valueDes);
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SourceIn),
          ) as SourceIn;
          result.source_.replace(valueDes);
          break;
        case r'visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Visibility),
          ) as Visibility;
          result.visibility = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecipeIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecipeInBuilder();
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

class RecipeInLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const RecipeInLanguageEnum en = _$recipeInLanguageEnum_en;
  @BuiltValueEnumConst(wireName: r'he')
  static const RecipeInLanguageEnum he = _$recipeInLanguageEnum_he;

  static Serializer<RecipeInLanguageEnum> get serializer => _$recipeInLanguageEnumSerializer;

  const RecipeInLanguageEnum._(String name): super(name);

  static BuiltSet<RecipeInLanguageEnum> get values => _$recipeInLanguageEnumValues;
  static RecipeInLanguageEnum valueOf(String name) => _$recipeInLanguageEnumValueOf(name);
}

