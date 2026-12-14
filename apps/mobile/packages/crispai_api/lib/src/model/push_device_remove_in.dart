//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_device_remove_in.g.dart';

/// PushDeviceRemoveIn
///
/// Properties:
/// * [token] - The endpoint or registration token to stop sending to.
@BuiltValue()
abstract class PushDeviceRemoveIn implements Built<PushDeviceRemoveIn, PushDeviceRemoveInBuilder> {
  /// The endpoint or registration token to stop sending to.
  @BuiltValueField(wireName: r'token')
  String get token;

  PushDeviceRemoveIn._();

  factory PushDeviceRemoveIn([void updates(PushDeviceRemoveInBuilder b)]) = _$PushDeviceRemoveIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushDeviceRemoveInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushDeviceRemoveIn> get serializer => _$PushDeviceRemoveInSerializer();
}

class _$PushDeviceRemoveInSerializer implements PrimitiveSerializer<PushDeviceRemoveIn> {
  @override
  final Iterable<Type> types = const [PushDeviceRemoveIn, _$PushDeviceRemoveIn];

  @override
  final String wireName = r'PushDeviceRemoveIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushDeviceRemoveIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PushDeviceRemoveIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushDeviceRemoveInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushDeviceRemoveIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushDeviceRemoveInBuilder();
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

