//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/email_notification_settings.dart';
import 'package:crispai_api/src/model/in_app_notification_settings.dart';
import 'package:crispai_api/src/model/push_notification_settings.dart';
import 'package:crispai_api/src/model/announcement_settings.dart';
import 'package:crispai_api/src/model/quiet_hours.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notification_settings.g.dart';

/// NotificationSettings
///
/// Properties:
/// * [inApp] 
/// * [push] 
/// * [email] 
/// * [announcements] 
/// * [quietHours] 
@BuiltValue()
abstract class NotificationSettings implements Built<NotificationSettings, NotificationSettingsBuilder> {
  @BuiltValueField(wireName: r'in_app')
  InAppNotificationSettings? get inApp;

  @BuiltValueField(wireName: r'push')
  PushNotificationSettings? get push;

  @BuiltValueField(wireName: r'email')
  EmailNotificationSettings? get email;

  @BuiltValueField(wireName: r'announcements')
  AnnouncementSettings? get announcements;

  @BuiltValueField(wireName: r'quiet_hours')
  QuietHours? get quietHours;

  NotificationSettings._();

  factory NotificationSettings([void updates(NotificationSettingsBuilder b)]) = _$NotificationSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationSettingsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationSettings> get serializer => _$NotificationSettingsSerializer();
}

class _$NotificationSettingsSerializer implements PrimitiveSerializer<NotificationSettings> {
  @override
  final Iterable<Type> types = const [NotificationSettings, _$NotificationSettings];

  @override
  final String wireName = r'NotificationSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.inApp != null) {
      yield r'in_app';
      yield serializers.serialize(
        object.inApp,
        specifiedType: const FullType(InAppNotificationSettings),
      );
    }
    if (object.push != null) {
      yield r'push';
      yield serializers.serialize(
        object.push,
        specifiedType: const FullType(PushNotificationSettings),
      );
    }
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
        specifiedType: const FullType(EmailNotificationSettings),
      );
    }
    if (object.announcements != null) {
      yield r'announcements';
      yield serializers.serialize(
        object.announcements,
        specifiedType: const FullType(AnnouncementSettings),
      );
    }
    if (object.quietHours != null) {
      yield r'quiet_hours';
      yield serializers.serialize(
        object.quietHours,
        specifiedType: const FullType(QuietHours),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'in_app':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(InAppNotificationSettings),
          ) as InAppNotificationSettings;
          result.inApp.replace(valueDes);
          break;
        case r'push':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PushNotificationSettings),
          ) as PushNotificationSettings;
          result.push.replace(valueDes);
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(EmailNotificationSettings),
          ) as EmailNotificationSettings;
          result.email.replace(valueDes);
          break;
        case r'announcements':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AnnouncementSettings),
          ) as AnnouncementSettings;
          result.announcements.replace(valueDes);
          break;
        case r'quiet_hours':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(QuietHours),
          ) as QuietHours;
          result.quietHours.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NotificationSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationSettingsBuilder();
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

