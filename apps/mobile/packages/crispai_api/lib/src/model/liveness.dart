//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/check_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'liveness.g.dart';

/// Liveness
///
/// Properties:
/// * [status] - Always `ok` when the process can serve requests.
@BuiltValue()
abstract class Liveness implements Built<Liveness, LivenessBuilder> {
  /// Always `ok` when the process can serve requests.
  @BuiltValueField(wireName: r'status')
  CheckStatus get status;
  // enum statusEnum {  ok,  fail,  };

  Liveness._();

  factory Liveness([void updates(LivenessBuilder b)]) = _$Liveness;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LivenessBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Liveness> get serializer => _$LivenessSerializer();
}

class _$LivenessSerializer implements PrimitiveSerializer<Liveness> {
  @override
  final Iterable<Type> types = const [Liveness, _$Liveness];

  @override
  final String wireName = r'Liveness';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Liveness object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(CheckStatus),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Liveness object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LivenessBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CheckStatus),
          ) as CheckStatus;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Liveness deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LivenessBuilder();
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

