//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/web_push_config.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_config.g.dart';

/// PushConfig
///
/// Properties:
/// * [web] 
/// * [android] - Whether the server can send Android pushes (FCM).
@BuiltValue()
abstract class PushConfig implements Built<PushConfig, PushConfigBuilder> {
  @BuiltValueField(wireName: r'web')
  WebPushConfig get web;

  /// Whether the server can send Android pushes (FCM).
  @BuiltValueField(wireName: r'android')
  bool get android;

  PushConfig._();

  factory PushConfig([void updates(PushConfigBuilder b)]) = _$PushConfig;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushConfigBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushConfig> get serializer => _$PushConfigSerializer();
}

class _$PushConfigSerializer implements PrimitiveSerializer<PushConfig> {
  @override
  final Iterable<Type> types = const [PushConfig, _$PushConfig];

  @override
  final String wireName = r'PushConfig';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'web';
    yield serializers.serialize(
      object.web,
      specifiedType: const FullType(WebPushConfig),
    );
    yield r'android';
    yield serializers.serialize(
      object.android,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PushConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushConfigBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'web':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WebPushConfig),
          ) as WebPushConfig;
          result.web.replace(valueDes);
          break;
        case r'android':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.android = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushConfig deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushConfigBuilder();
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

