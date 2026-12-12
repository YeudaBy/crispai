//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/media_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'activity_recipe.g.dart';

/// ActivityRecipe
///
/// Properties:
/// * [id] 
/// * [slug] 
/// * [title] 
/// * [language] - Render the title with this `lang` and its direction.
/// * [cover] 
/// * [author] 
@BuiltValue()
abstract class ActivityRecipe implements Built<ActivityRecipe, ActivityRecipeBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'slug')
  String get slug;

  @BuiltValueField(wireName: r'title')
  String get title;

  /// Render the title with this `lang` and its direction.
  @BuiltValueField(wireName: r'language')
  String get language;

  @BuiltValueField(wireName: r'cover')
  MediaRef? get cover;

  @BuiltValueField(wireName: r'author')
  UserSummary get author;

  ActivityRecipe._();

  factory ActivityRecipe([void updates(ActivityRecipeBuilder b)]) = _$ActivityRecipe;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ActivityRecipeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ActivityRecipe> get serializer => _$ActivityRecipeSerializer();
}

class _$ActivityRecipeSerializer implements PrimitiveSerializer<ActivityRecipe> {
  @override
  final Iterable<Type> types = const [ActivityRecipe, _$ActivityRecipe];

  @override
  final String wireName = r'ActivityRecipe';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ActivityRecipe object, {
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
    yield r'author';
    yield serializers.serialize(
      object.author,
      specifiedType: const FullType(UserSummary),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ActivityRecipe object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ActivityRecipeBuilder result,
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
        case r'author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserSummary),
          ) as UserSummary;
          result.author.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ActivityRecipe deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ActivityRecipeBuilder();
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

