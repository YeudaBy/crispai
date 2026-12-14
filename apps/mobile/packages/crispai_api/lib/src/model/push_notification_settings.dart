//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_notification_settings.g.dart';

/// Which notification types are sent as a push to your phone and browsers. Likes are off by default because they come in bursts.
///
/// Properties:
/// * [follow] 
/// * [like] 
/// * [comment] 
/// * [reply] 
/// * [mention] 
/// * [fork] 
/// * [cooked] 
@BuiltValue()
abstract class PushNotificationSettings implements Built<PushNotificationSettings, PushNotificationSettingsBuilder> {
  @BuiltValueField(wireName: r'follow')
  bool? get follow;

  @BuiltValueField(wireName: r'like')
  bool? get like;

  @BuiltValueField(wireName: r'comment')
  bool? get comment;

  @BuiltValueField(wireName: r'reply')
  bool? get reply;

  @BuiltValueField(wireName: r'mention')
  bool? get mention;

  @BuiltValueField(wireName: r'fork')
  bool? get fork;

  @BuiltValueField(wireName: r'cooked')
  bool? get cooked;

  PushNotificationSettings._();

  factory PushNotificationSettings([void updates(PushNotificationSettingsBuilder b)]) = _$PushNotificationSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushNotificationSettingsBuilder b) => b
      ..follow = true
      ..like = false
      ..comment = true
      ..reply = true
      ..mention = true
      ..fork = true
      ..cooked = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushNotificationSettings> get serializer => _$PushNotificationSettingsSerializer();
}

class _$PushNotificationSettingsSerializer implements PrimitiveSerializer<PushNotificationSettings> {
  @override
  final Iterable<Type> types = const [PushNotificationSettings, _$PushNotificationSettings];

  @override
  final String wireName = r'PushNotificationSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushNotificationSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.follow != null) {
      yield r'follow';
      yield serializers.serialize(
        object.follow,
        specifiedType: const FullType(bool),
      );
    }
    if (object.like != null) {
      yield r'like';
      yield serializers.serialize(
        object.like,
        specifiedType: const FullType(bool),
      );
    }
    if (object.comment != null) {
      yield r'comment';
      yield serializers.serialize(
        object.comment,
        specifiedType: const FullType(bool),
      );
    }
    if (object.reply != null) {
      yield r'reply';
      yield serializers.serialize(
        object.reply,
        specifiedType: const FullType(bool),
      );
    }
    if (object.mention != null) {
      yield r'mention';
      yield serializers.serialize(
        object.mention,
        specifiedType: const FullType(bool),
      );
    }
    if (object.fork != null) {
      yield r'fork';
      yield serializers.serialize(
        object.fork,
        specifiedType: const FullType(bool),
      );
    }
    if (object.cooked != null) {
      yield r'cooked';
      yield serializers.serialize(
        object.cooked,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PushNotificationSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushNotificationSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'follow':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.follow = valueDes;
          break;
        case r'like':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.like = valueDes;
          break;
        case r'comment':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.comment = valueDes;
          break;
        case r'reply':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.reply = valueDes;
          break;
        case r'mention':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.mention = valueDes;
          break;
        case r'fork':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.fork = valueDes;
          break;
        case r'cooked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.cooked = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushNotificationSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushNotificationSettingsBuilder();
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

