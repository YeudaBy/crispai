//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'announcement_settings.g.dart';

/// News from the CrispAI team. Push and email are opt-in.
///
/// Properties:
/// * [inApp] - Show announcements in the notification list.
/// * [push] - Send announcements as a push.
/// * [email] - Send announcements by email.
@BuiltValue()
abstract class AnnouncementSettings implements Built<AnnouncementSettings, AnnouncementSettingsBuilder> {
  /// Show announcements in the notification list.
  @BuiltValueField(wireName: r'in_app')
  bool? get inApp;

  /// Send announcements as a push.
  @BuiltValueField(wireName: r'push')
  bool? get push;

  /// Send announcements by email.
  @BuiltValueField(wireName: r'email')
  bool? get email;

  AnnouncementSettings._();

  factory AnnouncementSettings([void updates(AnnouncementSettingsBuilder b)]) = _$AnnouncementSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnnouncementSettingsBuilder b) => b
      ..inApp = true
      ..push = false
      ..email = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnnouncementSettings> get serializer => _$AnnouncementSettingsSerializer();
}

class _$AnnouncementSettingsSerializer implements PrimitiveSerializer<AnnouncementSettings> {
  @override
  final Iterable<Type> types = const [AnnouncementSettings, _$AnnouncementSettings];

  @override
  final String wireName = r'AnnouncementSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnnouncementSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.inApp != null) {
      yield r'in_app';
      yield serializers.serialize(
        object.inApp,
        specifiedType: const FullType(bool),
      );
    }
    if (object.push != null) {
      yield r'push';
      yield serializers.serialize(
        object.push,
        specifiedType: const FullType(bool),
      );
    }
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AnnouncementSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnnouncementSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'in_app':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.inApp = valueDes;
          break;
        case r'push':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.push = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.email = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnnouncementSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnnouncementSettingsBuilder();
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

