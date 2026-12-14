//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/announcement_channels.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'announcement_in.g.dart';

/// AnnouncementIn
///
/// Properties:
/// * [title] - Short headline; the push title and email subject.
/// * [body] - Plain text. Pushes show about the first 240 characters.
/// * [url] 
/// * [channels] 
/// * [onlyMe] - Send only to yourself, on every chosen channel, to see how it looks.
@BuiltValue()
abstract class AnnouncementIn implements Built<AnnouncementIn, AnnouncementInBuilder> {
  /// Short headline; the push title and email subject.
  @BuiltValueField(wireName: r'title')
  String get title;

  /// Plain text. Pushes show about the first 240 characters.
  @BuiltValueField(wireName: r'body')
  String get body;

  @BuiltValueField(wireName: r'url')
  String? get url;

  @BuiltValueField(wireName: r'channels')
  AnnouncementChannels? get channels;

  /// Send only to yourself, on every chosen channel, to see how it looks.
  @BuiltValueField(wireName: r'only_me')
  bool? get onlyMe;

  AnnouncementIn._();

  factory AnnouncementIn([void updates(AnnouncementInBuilder b)]) = _$AnnouncementIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnnouncementInBuilder b) => b
      ..onlyMe = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnnouncementIn> get serializer => _$AnnouncementInSerializer();
}

class _$AnnouncementInSerializer implements PrimitiveSerializer<AnnouncementIn> {
  @override
  final Iterable<Type> types = const [AnnouncementIn, _$AnnouncementIn];

  @override
  final String wireName = r'AnnouncementIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnnouncementIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
    if (object.url != null) {
      yield r'url';
      yield serializers.serialize(
        object.url,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.channels != null) {
      yield r'channels';
      yield serializers.serialize(
        object.channels,
        specifiedType: const FullType(AnnouncementChannels),
      );
    }
    if (object.onlyMe != null) {
      yield r'only_me';
      yield serializers.serialize(
        object.onlyMe,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AnnouncementIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnnouncementInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        case r'url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.url = valueDes;
          break;
        case r'channels':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AnnouncementChannels),
          ) as AnnouncementChannels;
          result.channels.replace(valueDes);
          break;
        case r'only_me':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.onlyMe = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnnouncementIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnnouncementInBuilder();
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

