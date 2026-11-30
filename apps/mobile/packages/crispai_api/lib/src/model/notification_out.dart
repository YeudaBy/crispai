//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/notification_type.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notification_out.g.dart';

/// NotificationOut
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [actor] 
/// * [entityType] 
/// * [entityId] 
/// * [data] - Display data, e.g. `recipe_title`, `recipe_id`, `comment_excerpt`.
/// * [read] 
/// * [createdAt] 
@BuiltValue()
abstract class NotificationOut implements Built<NotificationOut, NotificationOutBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  NotificationType get type;
  // enum typeEnum {  follow,  like,  comment,  reply,  fork,  cooked,  mention,  system,  };

  @BuiltValueField(wireName: r'actor')
  UserSummary? get actor;

  @BuiltValueField(wireName: r'entity_type')
  String? get entityType;

  @BuiltValueField(wireName: r'entity_id')
  String? get entityId;

  /// Display data, e.g. `recipe_title`, `recipe_id`, `comment_excerpt`.
  @BuiltValueField(wireName: r'data')
  JsonObject get data;

  @BuiltValueField(wireName: r'read')
  bool get read;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  NotificationOut._();

  factory NotificationOut([void updates(NotificationOutBuilder b)]) = _$NotificationOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationOut> get serializer => _$NotificationOutSerializer();
}

class _$NotificationOutSerializer implements PrimitiveSerializer<NotificationOut> {
  @override
  final Iterable<Type> types = const [NotificationOut, _$NotificationOut];

  @override
  final String wireName = r'NotificationOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(NotificationType),
    );
    yield r'actor';
    yield object.actor == null ? null : serializers.serialize(
      object.actor,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'entity_type';
    yield object.entityType == null ? null : serializers.serialize(
      object.entityType,
      specifiedType: const FullType.nullable(String),
    );
    yield r'entity_id';
    yield object.entityId == null ? null : serializers.serialize(
      object.entityId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(JsonObject),
    );
    yield r'read';
    yield serializers.serialize(
      object.read,
      specifiedType: const FullType(bool),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationOutBuilder result,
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
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NotificationType),
          ) as NotificationType;
          result.type = valueDes;
          break;
        case r'actor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.actor.replace(valueDes);
          break;
        case r'entity_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.entityType = valueDes;
          break;
        case r'entity_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.entityId = valueDes;
          break;
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JsonObject),
          ) as JsonObject;
          result.data = valueDes;
          break;
        case r'read':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.read = valueDes;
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
  NotificationOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationOutBuilder();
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

