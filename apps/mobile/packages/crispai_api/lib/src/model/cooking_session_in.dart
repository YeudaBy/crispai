//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/timer_state.dart';
import 'package:crispai_api/src/model/servings2.dart';
import 'package:crispai_api/src/model/measurement_system.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'cooking_session_in.g.dart';

/// CookingSessionIn
///
/// Properties:
/// * [servings] 
/// * [measurementSystem] 
/// * [currentStepId] 
/// * [checkedIngredientIds] 
/// * [completedStepIds] 
/// * [timers] 
@BuiltValue()
abstract class CookingSessionIn implements Built<CookingSessionIn, CookingSessionInBuilder> {
  @BuiltValueField(wireName: r'servings')
  Servings2? get servings;

  @BuiltValueField(wireName: r'measurement_system')
  MeasurementSystem? get measurementSystem;
  // enum measurementSystemEnum {  metric,  imperial,  };

  @BuiltValueField(wireName: r'current_step_id')
  String? get currentStepId;

  @BuiltValueField(wireName: r'checked_ingredient_ids')
  BuiltList<String>? get checkedIngredientIds;

  @BuiltValueField(wireName: r'completed_step_ids')
  BuiltList<String>? get completedStepIds;

  @BuiltValueField(wireName: r'timers')
  BuiltList<TimerState>? get timers;

  CookingSessionIn._();

  factory CookingSessionIn([void updates(CookingSessionInBuilder b)]) = _$CookingSessionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CookingSessionInBuilder b) => b
      ..checkedIngredientIds = ListBuilder()
      ..completedStepIds = ListBuilder()
      ..timers = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<CookingSessionIn> get serializer => _$CookingSessionInSerializer();
}

class _$CookingSessionInSerializer implements PrimitiveSerializer<CookingSessionIn> {
  @override
  final Iterable<Type> types = const [CookingSessionIn, _$CookingSessionIn];

  @override
  final String wireName = r'CookingSessionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CookingSessionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.servings != null) {
      yield r'servings';
      yield serializers.serialize(
        object.servings,
        specifiedType: const FullType.nullable(Servings2),
      );
    }
    if (object.measurementSystem != null) {
      yield r'measurement_system';
      yield serializers.serialize(
        object.measurementSystem,
        specifiedType: const FullType.nullable(MeasurementSystem),
      );
    }
    if (object.currentStepId != null) {
      yield r'current_step_id';
      yield serializers.serialize(
        object.currentStepId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.checkedIngredientIds != null) {
      yield r'checked_ingredient_ids';
      yield serializers.serialize(
        object.checkedIngredientIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.completedStepIds != null) {
      yield r'completed_step_ids';
      yield serializers.serialize(
        object.completedStepIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.timers != null) {
      yield r'timers';
      yield serializers.serialize(
        object.timers,
        specifiedType: const FullType(BuiltList, [FullType(TimerState)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CookingSessionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CookingSessionInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'servings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Servings2),
          ) as Servings2?;
          if (valueDes == null) continue;
          result.servings.replace(valueDes);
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CookingSessionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CookingSessionInBuilder();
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

