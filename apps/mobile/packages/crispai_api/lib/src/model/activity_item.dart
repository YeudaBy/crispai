//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/activity_kind.dart';
import 'package:crispai_api/src/model/reaction_summary.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/media_ref.dart';
import 'package:crispai_api/src/model/activity_recipe.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'activity_item.g.dart';

/// ActivityItem
///
/// Properties:
/// * [id] - Stable key for lists: the kind and the id of what happened.
/// * [kind] 
/// * [actor] 
/// * [recipe] 
/// * [photo] 
/// * [text] 
/// * [targetId] - What to react to: the cooked post, the comment or the published recipe. Its reaction target type follows `kind`: cooked_post, comment or recipe.
/// * [reactions] 
/// * [createdAt] 
@BuiltValue()
abstract class ActivityItem implements Built<ActivityItem, ActivityItemBuilder> {
  /// Stable key for lists: the kind and the id of what happened.
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  ActivityKind get kind;
  // enum kindEnum {  cooked,  published,  commented,  };

  @BuiltValueField(wireName: r'actor')
  UserSummary? get actor;

  @BuiltValueField(wireName: r'recipe')
  ActivityRecipe get recipe;

  @BuiltValueField(wireName: r'photo')
  MediaRef? get photo;

  @BuiltValueField(wireName: r'text')
  String? get text;

  /// What to react to: the cooked post, the comment or the published recipe. Its reaction target type follows `kind`: cooked_post, comment or recipe.
  @BuiltValueField(wireName: r'target_id')
  String get targetId;

  @BuiltValueField(wireName: r'reactions')
  ReactionSummary? get reactions;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  ActivityItem._();

  factory ActivityItem([void updates(ActivityItemBuilder b)]) = _$ActivityItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ActivityItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ActivityItem> get serializer => _$ActivityItemSerializer();
}

class _$ActivityItemSerializer implements PrimitiveSerializer<ActivityItem> {
  @override
  final Iterable<Type> types = const [ActivityItem, _$ActivityItem];

  @override
  final String wireName = r'ActivityItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ActivityItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(ActivityKind),
    );
    yield r'actor';
    yield object.actor == null ? null : serializers.serialize(
      object.actor,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'recipe';
    yield serializers.serialize(
      object.recipe,
      specifiedType: const FullType(ActivityRecipe),
    );
    yield r'photo';
    yield object.photo == null ? null : serializers.serialize(
      object.photo,
      specifiedType: const FullType.nullable(MediaRef),
    );
    yield r'text';
    yield object.text == null ? null : serializers.serialize(
      object.text,
      specifiedType: const FullType.nullable(String),
    );
    yield r'target_id';
    yield serializers.serialize(
      object.targetId,
      specifiedType: const FullType(String),
    );
    if (object.reactions != null) {
      yield r'reactions';
      yield serializers.serialize(
        object.reactions,
        specifiedType: const FullType(ReactionSummary),
      );
    }
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ActivityItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ActivityItemBuilder result,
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
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ActivityKind),
          ) as ActivityKind;
          result.kind = valueDes;
          break;
        case r'actor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.actor.replace(valueDes);
          break;
        case r'recipe':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ActivityRecipe),
          ) as ActivityRecipe;
          result.recipe.replace(valueDes);
          break;
        case r'photo':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MediaRef),
          ) as MediaRef?;
          if (valueDes == null) continue;
          result.photo.replace(valueDes);
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.text = valueDes;
          break;
        case r'target_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.targetId = valueDes;
          break;
        case r'reactions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReactionSummary),
          ) as ReactionSummary;
          result.reactions.replace(valueDes);
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ActivityItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ActivityItemBuilder();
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

