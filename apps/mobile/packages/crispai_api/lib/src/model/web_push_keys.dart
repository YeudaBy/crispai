//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'web_push_keys.g.dart';

/// WebPushKeys
///
/// Properties:
/// * [p256dh] - The subscription's `keys.p256dh` (base64url).
/// * [auth] - The subscription's `keys.auth` (base64url).
@BuiltValue()
abstract class WebPushKeys implements Built<WebPushKeys, WebPushKeysBuilder> {
  /// The subscription's `keys.p256dh` (base64url).
  @BuiltValueField(wireName: r'p256dh')
  String get p256dh;

  /// The subscription's `keys.auth` (base64url).
  @BuiltValueField(wireName: r'auth')
  String get auth;

  WebPushKeys._();

  factory WebPushKeys([void updates(WebPushKeysBuilder b)]) = _$WebPushKeys;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WebPushKeysBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WebPushKeys> get serializer => _$WebPushKeysSerializer();
}

class _$WebPushKeysSerializer implements PrimitiveSerializer<WebPushKeys> {
  @override
  final Iterable<Type> types = const [WebPushKeys, _$WebPushKeys];

  @override
  final String wireName = r'WebPushKeys';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WebPushKeys object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'p256dh';
    yield serializers.serialize(
      object.p256dh,
      specifiedType: const FullType(String),
    );
    yield r'auth';
    yield serializers.serialize(
      object.auth,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WebPushKeys object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WebPushKeysBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'p256dh':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.p256dh = valueDes;
          break;
        case r'auth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.auth = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WebPushKeys deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WebPushKeysBuilder();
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

