//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'email_notification_settings.g.dart';

/// Which notification types are also sent by email. All off by default; account emails (verification, password reset) are always sent.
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
abstract class EmailNotificationSettings implements Built<EmailNotificationSettings, EmailNotificationSettingsBuilder> {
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

  EmailNotificationSettings._();

  factory EmailNotificationSettings([void updates(EmailNotificationSettingsBuilder b)]) = _$EmailNotificationSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EmailNotificationSettingsBuilder b) => b
      ..follow = false
      ..like = false
      ..comment = false
      ..reply = false
      ..mention = false
      ..fork = false
      ..cooked = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<EmailNotificationSettings> get serializer => _$EmailNotificationSettingsSerializer();
}

class _$EmailNotificationSettingsSerializer implements PrimitiveSerializer<EmailNotificationSettings> {
  @override
  final Iterable<Type> types = const [EmailNotificationSettings, _$EmailNotificationSettings];

  @override
  final String wireName = r'EmailNotificationSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EmailNotificationSettings object, {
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
    EmailNotificationSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EmailNotificationSettingsBuilder result,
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
  EmailNotificationSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EmailNotificationSettingsBuilder();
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

