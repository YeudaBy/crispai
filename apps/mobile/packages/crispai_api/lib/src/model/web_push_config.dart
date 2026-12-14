//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'web_push_config.g.dart';

/// WebPushConfig
///
/// Properties:
/// * [enabled] - Whether the server can send web pushes.
/// * [vapidPublicKey] 
@BuiltValue()
abstract class WebPushConfig implements Built<WebPushConfig, WebPushConfigBuilder> {
  /// Whether the server can send web pushes.
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  @BuiltValueField(wireName: r'vapid_public_key')
  String? get vapidPublicKey;

  WebPushConfig._();

  factory WebPushConfig([void updates(WebPushConfigBuilder b)]) = _$WebPushConfig;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WebPushConfigBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WebPushConfig> get serializer => _$WebPushConfigSerializer();
}

class _$WebPushConfigSerializer implements PrimitiveSerializer<WebPushConfig> {
  @override
  final Iterable<Type> types = const [WebPushConfig, _$WebPushConfig];

  @override
  final String wireName = r'WebPushConfig';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WebPushConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    yield r'vapid_public_key';
    yield object.vapidPublicKey == null ? null : serializers.serialize(
      object.vapidPublicKey,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WebPushConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WebPushConfigBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        case r'vapid_public_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.vapidPublicKey = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WebPushConfig deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WebPushConfigBuilder();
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

