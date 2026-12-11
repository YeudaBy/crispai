//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/report_target.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/moderation_state.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reported_content.g.dart';

/// ReportedContent
///
/// Properties:
/// * [type] 
/// * [id] 
/// * [available] - False when the content or account was deleted.
/// * [title] 
/// * [excerpt] 
/// * [author] 
/// * [recipeId] 
/// * [recipeSlug] 
/// * [moderationState] 
@BuiltValue()
abstract class ReportedContent implements Built<ReportedContent, ReportedContentBuilder> {
  @BuiltValueField(wireName: r'type')
  ReportTarget get type;
  // enum typeEnum {  recipe,  comment,  user,  cooked_post,  };

  @BuiltValueField(wireName: r'id')
  String get id;

  /// False when the content or account was deleted.
  @BuiltValueField(wireName: r'available')
  bool get available;

  @BuiltValueField(wireName: r'title')
  String? get title;

  @BuiltValueField(wireName: r'excerpt')
  String? get excerpt;

  @BuiltValueField(wireName: r'author')
  UserSummary? get author;

  @BuiltValueField(wireName: r'recipe_id')
  String? get recipeId;

  @BuiltValueField(wireName: r'recipe_slug')
  String? get recipeSlug;

  @BuiltValueField(wireName: r'moderation_state')
  ModerationState? get moderationState;
  // enum moderationStateEnum {  ok,  hidden,  under_review,  };

  ReportedContent._();

  factory ReportedContent([void updates(ReportedContentBuilder b)]) = _$ReportedContent;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportedContentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportedContent> get serializer => _$ReportedContentSerializer();
}

class _$ReportedContentSerializer implements PrimitiveSerializer<ReportedContent> {
  @override
  final Iterable<Type> types = const [ReportedContent, _$ReportedContent];

  @override
  final String wireName = r'ReportedContent';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportedContent object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(ReportTarget),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'available';
    yield serializers.serialize(
      object.available,
      specifiedType: const FullType(bool),
    );
    yield r'title';
    yield object.title == null ? null : serializers.serialize(
      object.title,
      specifiedType: const FullType.nullable(String),
    );
    yield r'excerpt';
    yield object.excerpt == null ? null : serializers.serialize(
      object.excerpt,
      specifiedType: const FullType.nullable(String),
    );
    yield r'author';
    yield object.author == null ? null : serializers.serialize(
      object.author,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'recipe_id';
    yield object.recipeId == null ? null : serializers.serialize(
      object.recipeId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'recipe_slug';
    yield object.recipeSlug == null ? null : serializers.serialize(
      object.recipeSlug,
      specifiedType: const FullType.nullable(String),
    );
    yield r'moderation_state';
    yield object.moderationState == null ? null : serializers.serialize(
      object.moderationState,
      specifiedType: const FullType.nullable(ModerationState),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportedContent object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportedContentBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportTarget),
          ) as ReportTarget;
          result.type = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'available':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.available = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.title = valueDes;
          break;
        case r'excerpt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.excerpt = valueDes;
          break;
        case r'author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.author.replace(valueDes);
          break;
        case r'recipe_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recipeId = valueDes;
          break;
        case r'recipe_slug':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recipeSlug = valueDes;
          break;
        case r'moderation_state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ModerationState),
          ) as ModerationState?;
          if (valueDes == null) continue;
          result.moderationState = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportedContent deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportedContentBuilder();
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

