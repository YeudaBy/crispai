//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/web_push_keys.dart';
import 'package:crispai_api/src/model/push_platform.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_device_in.g.dart';

/// PushDeviceIn
///
/// Properties:
/// * [platform] 
/// * [token] - Web: the subscription's endpoint URL. Android: the FCM registration token.
/// * [keys] 
@BuiltValue()
abstract class PushDeviceIn implements Built<PushDeviceIn, PushDeviceInBuilder> {
  @BuiltValueField(wireName: r'platform')
  PushPlatform get platform;
  // enum platformEnum {  web,  android,  ios,  };

  /// Web: the subscription's endpoint URL. Android: the FCM registration token.
  @BuiltValueField(wireName: r'token')
  String get token;

  @BuiltValueField(wireName: r'keys')
  WebPushKeys? get keys;

  PushDeviceIn._();

  factory PushDeviceIn([void updates(PushDeviceInBuilder b)]) = _$PushDeviceIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushDeviceInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushDeviceIn> get serializer => _$PushDeviceInSerializer();
}

class _$PushDeviceInSerializer implements PrimitiveSerializer<PushDeviceIn> {
  @override
  final Iterable<Type> types = const [PushDeviceIn, _$PushDeviceIn];

  @override
  final String wireName = r'PushDeviceIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushDeviceIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'platform';
    yield serializers.serialize(
      object.platform,
      specifiedType: const FullType(PushPlatform),
    );
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
    if (object.keys != null) {
      yield r'keys';
      yield serializers.serialize(
        object.keys,
        specifiedType: const FullType.nullable(WebPushKeys),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PushDeviceIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushDeviceInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PushPlatform),
          ) as PushPlatform;
          result.platform = valueDes;
          break;
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        case r'keys':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(WebPushKeys),
          ) as WebPushKeys?;
          if (valueDes == null) continue;
          result.keys.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushDeviceIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushDeviceInBuilder();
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

