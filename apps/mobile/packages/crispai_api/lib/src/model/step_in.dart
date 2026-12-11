//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_line_in_id.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/step_in_ingredient_ids_inner.dart';
import 'package:crispai_api/src/model/temperature_c.dart';
import 'package:crispai_api/src/model/timer_in.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'step_in.g.dart';

/// StepIn
///
/// Properties:
/// * [id] 
/// * [text] 
/// * [mediaId] 
/// * [temperatureC] 
/// * [minutes] 
/// * [timeKind] 
/// * [timers] 
/// * [ingredientIds] - Ingredients used in this step (shown in cooking mode).
@BuiltValue()
abstract class StepIn implements Built<StepIn, StepInBuilder> {
  @BuiltValueField(wireName: r'id')
  IngredientLineInId? get id;

  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'media_id')
  String? get mediaId;

  @BuiltValueField(wireName: r'temperature_c')
  TemperatureC? get temperatureC;

  @BuiltValueField(wireName: r'minutes')
  int? get minutes;

  @BuiltValueField(wireName: r'time_kind')
  StepInTimeKindEnum? get timeKind;
  // enum timeKindEnum {  prep,  cook,  rest,  };

  @BuiltValueField(wireName: r'timers')
  BuiltList<TimerIn>? get timers;

  /// Ingredients used in this step (shown in cooking mode).
  @BuiltValueField(wireName: r'ingredient_ids')
  BuiltList<StepInIngredientIdsInner>? get ingredientIds;

  StepIn._();

  factory StepIn([void updates(StepInBuilder b)]) = _$StepIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StepInBuilder b) => b
      ..timers = ListBuilder()
      ..ingredientIds = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<StepIn> get serializer => _$StepInSerializer();
}

class _$StepInSerializer implements PrimitiveSerializer<StepIn> {
  @override
  final Iterable<Type> types = const [StepIn, _$StepIn];

  @override
  final String wireName = r'StepIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StepIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType.nullable(IngredientLineInId),
      );
    }
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    if (object.mediaId != null) {
      yield r'media_id';
      yield serializers.serialize(
        object.mediaId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.temperatureC != null) {
      yield r'temperature_c';
      yield serializers.serialize(
        object.temperatureC,
        specifiedType: const FullType.nullable(TemperatureC),
      );
    }
    if (object.minutes != null) {
      yield r'minutes';
      yield serializers.serialize(
        object.minutes,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.timeKind != null) {
      yield r'time_kind';
      yield serializers.serialize(
        object.timeKind,
        specifiedType: const FullType.nullable(StepInTimeKindEnum),
      );
    }
    if (object.timers != null) {
      yield r'timers';
      yield serializers.serialize(
        object.timers,
        specifiedType: const FullType(BuiltList, [FullType(TimerIn)]),
      );
    }
    if (object.ingredientIds != null) {
      yield r'ingredient_ids';
      yield serializers.serialize(
        object.ingredientIds,
        specifiedType: const FullType(BuiltList, [FullType(StepInIngredientIdsInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    StepIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StepInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IngredientLineInId),
          ) as IngredientLineInId?;
          if (valueDes == null) continue;
          result.id.replace(valueDes);
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'media_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.mediaId = valueDes;
          break;
        case r'temperature_c':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TemperatureC),
          ) as TemperatureC?;
          if (valueDes == null) continue;
          result.temperatureC.replace(valueDes);
          break;
        case r'minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.minutes = valueDes;
          break;
        case r'time_kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(StepInTimeKindEnum),
          ) as StepInTimeKindEnum?;
          if (valueDes == null) continue;
          result.timeKind = valueDes;
          break;
        case r'timers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TimerIn)]),
          ) as BuiltList<TimerIn>;
          result.timers.replace(valueDes);
          break;
        case r'ingredient_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StepInIngredientIdsInner)]),
          ) as BuiltList<StepInIngredientIdsInner>;
          result.ingredientIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StepIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StepInBuilder();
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

class StepInTimeKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'prep')
  static const StepInTimeKindEnum prep = _$stepInTimeKindEnum_prep;
  @BuiltValueEnumConst(wireName: r'cook')
  static const StepInTimeKindEnum cook = _$stepInTimeKindEnum_cook;
  @BuiltValueEnumConst(wireName: r'rest')
  static const StepInTimeKindEnum rest = _$stepInTimeKindEnum_rest;

  static Serializer<StepInTimeKindEnum> get serializer => _$stepInTimeKindEnumSerializer;

  const StepInTimeKindEnum._(String name): super(name);

  static BuiltSet<StepInTimeKindEnum> get values => _$stepInTimeKindEnumValues;
  static StepInTimeKindEnum valueOf(String name) => _$stepInTimeKindEnumValueOf(name);
}

