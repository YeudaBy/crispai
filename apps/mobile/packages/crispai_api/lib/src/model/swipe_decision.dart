//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/swipe_action.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'swipe_decision.g.dart';

/// SwipeDecision
///
/// Properties:
/// * [recipeId] 
/// * [action] 
/// * [saved] - Whether the recipe is in your collections now.
/// * [saveCount] 
@BuiltValue()
abstract class SwipeDecision implements Built<SwipeDecision, SwipeDecisionBuilder> {
  @BuiltValueField(wireName: r'recipe_id')
  String get recipeId;

  @BuiltValueField(wireName: r'action')
  SwipeAction get action;
  // enum actionEnum {  save,  skip,  };

  /// Whether the recipe is in your collections now.
  @BuiltValueField(wireName: r'saved')
  bool get saved;

  @BuiltValueField(wireName: r'save_count')
  int get saveCount;

  SwipeDecision._();

  factory SwipeDecision([void updates(SwipeDecisionBuilder b)]) = _$SwipeDecision;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SwipeDecisionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SwipeDecision> get serializer => _$SwipeDecisionSerializer();
}

class _$SwipeDecisionSerializer implements PrimitiveSerializer<SwipeDecision> {
  @override
  final Iterable<Type> types = const [SwipeDecision, _$SwipeDecision];

  @override
  final String wireName = r'SwipeDecision';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SwipeDecision object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'recipe_id';
    yield serializers.serialize(
      object.recipeId,
      specifiedType: const FullType(String),
    );
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(SwipeAction),
    );
    yield r'saved';
    yield serializers.serialize(
      object.saved,
      specifiedType: const FullType(bool),
    );
    yield r'save_count';
    yield serializers.serialize(
      object.saveCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SwipeDecision object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SwipeDecisionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'recipe_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.recipeId = valueDes;
          break;
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SwipeAction),
          ) as SwipeAction;
          result.action = valueDes;
          break;
        case r'saved':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.saved = valueDes;
          break;
        case r'save_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.saveCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SwipeDecision deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SwipeDecisionBuilder();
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

