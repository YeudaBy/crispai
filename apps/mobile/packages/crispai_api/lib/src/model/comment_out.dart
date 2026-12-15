//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/reaction_summary.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'comment_out.g.dart';

/// CommentOut
///
/// Properties:
/// * [id] 
/// * [recipeId] 
/// * [parentId] 
/// * [author] 
/// * [body] 
/// * [isPinned] 
/// * [isRecipeAuthor] - Written by the recipe's author (badge).
/// * [canEdit] 
/// * [canDelete] 
/// * [editedAt] 
/// * [createdAt] 
/// * [reactions] 
/// * [replies] 
@BuiltValue()
abstract class CommentOut implements Built<CommentOut, CommentOutBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'recipe_id')
  String get recipeId;

  @BuiltValueField(wireName: r'parent_id')
  String? get parentId;

  @BuiltValueField(wireName: r'author')
  UserSummary get author;

  @BuiltValueField(wireName: r'body')
  String get body;

  @BuiltValueField(wireName: r'is_pinned')
  bool get isPinned;

  /// Written by the recipe's author (badge).
  @BuiltValueField(wireName: r'is_recipe_author')
  bool get isRecipeAuthor;

  @BuiltValueField(wireName: r'can_edit')
  bool get canEdit;

  @BuiltValueField(wireName: r'can_delete')
  bool get canDelete;

  @BuiltValueField(wireName: r'edited_at')
  DateTime? get editedAt;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'reactions')
  ReactionSummary? get reactions;

  @BuiltValueField(wireName: r'replies')
  BuiltList<CommentOut>? get replies;

  CommentOut._();

  factory CommentOut([void updates(CommentOutBuilder b)]) = _$CommentOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommentOutBuilder b) => b
      ..replies = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<CommentOut> get serializer => _$CommentOutSerializer();
}

class _$CommentOutSerializer implements PrimitiveSerializer<CommentOut> {
  @override
  final Iterable<Type> types = const [CommentOut, _$CommentOut];

  @override
  final String wireName = r'CommentOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommentOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'recipe_id';
    yield serializers.serialize(
      object.recipeId,
      specifiedType: const FullType(String),
    );
    yield r'parent_id';
    yield object.parentId == null ? null : serializers.serialize(
      object.parentId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'author';
    yield serializers.serialize(
      object.author,
      specifiedType: const FullType(UserSummary),
    );
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
    yield r'is_pinned';
    yield serializers.serialize(
      object.isPinned,
      specifiedType: const FullType(bool),
    );
    yield r'is_recipe_author';
    yield serializers.serialize(
      object.isRecipeAuthor,
      specifiedType: const FullType(bool),
    );
    yield r'can_edit';
    yield serializers.serialize(
      object.canEdit,
      specifiedType: const FullType(bool),
    );
    yield r'can_delete';
    yield serializers.serialize(
      object.canDelete,
      specifiedType: const FullType(bool),
    );
    yield r'edited_at';
    yield object.editedAt == null ? null : serializers.serialize(
      object.editedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.reactions != null) {
      yield r'reactions';
      yield serializers.serialize(
        object.reactions,
        specifiedType: const FullType(ReactionSummary),
      );
    }
    if (object.replies != null) {
      yield r'replies';
      yield serializers.serialize(
        object.replies,
        specifiedType: const FullType(BuiltList, [FullType(CommentOut)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CommentOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommentOutBuilder result,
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
        case r'recipe_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.recipeId = valueDes;
          break;
        case r'parent_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parentId = valueDes;
          break;
        case r'author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserSummary),
          ) as UserSummary;
          result.author.replace(valueDes);
          break;
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        case r'is_pinned':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isPinned = valueDes;
          break;
        case r'is_recipe_author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isRecipeAuthor = valueDes;
          break;
        case r'can_edit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.canEdit = valueDes;
          break;
        case r'can_delete':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.canDelete = valueDes;
          break;
        case r'edited_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.editedAt = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'reactions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReactionSummary),
          ) as ReactionSummary;
          result.reactions.replace(valueDes);
          break;
        case r'replies':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CommentOut)]),
          ) as BuiltList<CommentOut>;
          result.replies.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CommentOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommentOutBuilder();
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

