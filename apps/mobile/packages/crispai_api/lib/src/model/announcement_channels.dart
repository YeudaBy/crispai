//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'announcement_channels.g.dart';

/// AnnouncementChannels
///
/// Properties:
/// * [inApp] - Add to the notification list.
/// * [push] - Send a push to phones and browsers.
/// * [email] - Send an email.
@BuiltValue()
abstract class AnnouncementChannels implements Built<AnnouncementChannels, AnnouncementChannelsBuilder> {
  /// Add to the notification list.
  @BuiltValueField(wireName: r'in_app')
  bool? get inApp;

  /// Send a push to phones and browsers.
  @BuiltValueField(wireName: r'push')
  bool? get push;

  /// Send an email.
  @BuiltValueField(wireName: r'email')
  bool? get email;

  AnnouncementChannels._();

  factory AnnouncementChannels([void updates(AnnouncementChannelsBuilder b)]) = _$AnnouncementChannels;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnnouncementChannelsBuilder b) => b
      ..inApp = true
      ..push = false
      ..email = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnnouncementChannels> get serializer => _$AnnouncementChannelsSerializer();
}

class _$AnnouncementChannelsSerializer implements PrimitiveSerializer<AnnouncementChannels> {
  @override
  final Iterable<Type> types = const [AnnouncementChannels, _$AnnouncementChannels];

  @override
  final String wireName = r'AnnouncementChannels';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnnouncementChannels object, {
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
    AnnouncementChannels object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnnouncementChannelsBuilder result,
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
  AnnouncementChannels deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnnouncementChannelsBuilder();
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

