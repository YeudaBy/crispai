//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/timer_state.dart';
import 'package:crispai_api/src/model/measurement_system.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'cooking_session_out.g.dart';

/// CookingSessionOut
///
/// Properties:
/// * [recipeId] 
/// * [servings] 
/// * [measurementSystem] 
/// * [currentStepId] 
/// * [checkedIngredientIds] 
/// * [completedStepIds] 
/// * [timers] 
/// * [updatedAt] 
@BuiltValue()
abstract class CookingSessionOut implements Built<CookingSessionOut, CookingSessionOutBuilder> {
  @BuiltValueField(wireName: r'recipe_id')
  String get recipeId;

  @BuiltValueField(wireName: r'servings')
  String? get servings;

  @BuiltValueField(wireName: r'measurement_system')
  MeasurementSystem? get measurementSystem;
  // enum measurementSystemEnum {  metric,  imperial,  };

  @BuiltValueField(wireName: r'current_step_id')
  String? get currentStepId;

  @BuiltValueField(wireName: r'checked_ingredient_ids')
  BuiltList<String> get checkedIngredientIds;

  @BuiltValueField(wireName: r'completed_step_ids')
  BuiltList<String> get completedStepIds;

  @BuiltValueField(wireName: r'timers')
  BuiltList<TimerState> get timers;

  @BuiltValueField(wireName: r'updated_at')
  DateTime get updatedAt;

  CookingSessionOut._();

  factory CookingSessionOut([void updates(CookingSessionOutBuilder b)]) = _$CookingSessionOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CookingSessionOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CookingSessionOut> get serializer => _$CookingSessionOutSerializer();
}

class _$CookingSessionOutSerializer implements PrimitiveSerializer<CookingSessionOut> {
  @override
  final Iterable<Type> types = const [CookingSessionOut, _$CookingSessionOut];

  @override
  final String wireName = r'CookingSessionOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CookingSessionOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'recipe_id';
    yield serializers.serialize(
      object.recipeId,
      specifiedType: const FullType(String),
    );
    yield r'servings';
    yield object.servings == null ? null : serializers.serialize(
      object.servings,
      specifiedType: const FullType.nullable(String),
    );
    yield r'measurement_system';
    yield object.measurementSystem == null ? null : serializers.serialize(
      object.measurementSystem,
      specifiedType: const FullType.nullable(MeasurementSystem),
    );
    yield r'current_step_id';
    yield object.currentStepId == null ? null : serializers.serialize(
      object.currentStepId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'checked_ingredient_ids';
    yield serializers.serialize(
      object.checkedIngredientIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'completed_step_ids';
    yield serializers.serialize(
      object.completedStepIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'timers';
    yield serializers.serialize(
      object.timers,
      specifiedType: const FullType(BuiltList, [FullType(TimerState)]),
    );
    yield r'updated_at';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CookingSessionOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CookingSessionOutBuilder result,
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
        case r'servings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.servings = valueDes;
          break;
        case r'measurement_system':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MeasurementSystem),
          ) as MeasurementSystem?;
          if (valueDes == null) continue;
          result.measurementSystem = valueDes;
          break;
        case r'current_step_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.currentStepId = valueDes;
          break;
        case r'checked_ingredient_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.checkedIngredientIds.replace(valueDes);
          break;
        case r'completed_step_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.completedStepIds.replace(valueDes);
          break;
        case r'timers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TimerState)]),
          ) as BuiltList<TimerState>;
          result.timers.replace(valueDes);
          break;
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CookingSessionOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CookingSessionOutBuilder();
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

