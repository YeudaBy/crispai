//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/swipe_action.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'swipe_decision_in.g.dart';

/// SwipeDecisionIn
///
/// Properties:
/// * [action] 
@BuiltValue()
abstract class SwipeDecisionIn implements Built<SwipeDecisionIn, SwipeDecisionInBuilder> {
  @BuiltValueField(wireName: r'action')
  SwipeAction get action;
  // enum actionEnum {  save,  skip,  };

  SwipeDecisionIn._();

  factory SwipeDecisionIn([void updates(SwipeDecisionInBuilder b)]) = _$SwipeDecisionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SwipeDecisionInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SwipeDecisionIn> get serializer => _$SwipeDecisionInSerializer();
}

class _$SwipeDecisionInSerializer implements PrimitiveSerializer<SwipeDecisionIn> {
  @override
  final Iterable<Type> types = const [SwipeDecisionIn, _$SwipeDecisionIn];

  @override
  final String wireName = r'SwipeDecisionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SwipeDecisionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(SwipeAction),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SwipeDecisionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SwipeDecisionInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SwipeAction),
          ) as SwipeAction;
          result.action = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SwipeDecisionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SwipeDecisionInBuilder();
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

