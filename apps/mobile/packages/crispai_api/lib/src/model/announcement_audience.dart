//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'announcement_audience.g.dart';

/// How many users each channel would reach right now.
///
/// Properties:
/// * [inApp] 
/// * [push] - Opted in and have at least one push device.
/// * [email] - Opted in and have a verified email.
/// * [pushAvailable] - Whether the server has push keys at all.
@BuiltValue()
abstract class AnnouncementAudience implements Built<AnnouncementAudience, AnnouncementAudienceBuilder> {
  @BuiltValueField(wireName: r'in_app')
  int get inApp;

  /// Opted in and have at least one push device.
  @BuiltValueField(wireName: r'push')
  int get push;

  /// Opted in and have a verified email.
  @BuiltValueField(wireName: r'email')
  int get email;

  /// Whether the server has push keys at all.
  @BuiltValueField(wireName: r'push_available')
  bool get pushAvailable;

  AnnouncementAudience._();

  factory AnnouncementAudience([void updates(AnnouncementAudienceBuilder b)]) = _$AnnouncementAudience;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnnouncementAudienceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnnouncementAudience> get serializer => _$AnnouncementAudienceSerializer();
}

class _$AnnouncementAudienceSerializer implements PrimitiveSerializer<AnnouncementAudience> {
  @override
  final Iterable<Type> types = const [AnnouncementAudience, _$AnnouncementAudience];

  @override
  final String wireName = r'AnnouncementAudience';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnnouncementAudience object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'in_app';
    yield serializers.serialize(
      object.inApp,
      specifiedType: const FullType(int),
    );
    yield r'push';
    yield serializers.serialize(
      object.push,
      specifiedType: const FullType(int),
    );
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(int),
    );
    yield r'push_available';
    yield serializers.serialize(
      object.pushAvailable,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AnnouncementAudience object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnnouncementAudienceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'in_app':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.inApp = valueDes;
          break;
        case r'push':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.push = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.email = valueDes;
          break;
        case r'push_available':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.pushAvailable = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnnouncementAudience deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnnouncementAudienceBuilder();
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

