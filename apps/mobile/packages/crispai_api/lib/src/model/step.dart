//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/timer.dart';
import 'package:crispai_api/src/model/media_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'step.g.dart';

/// Step
///
/// Properties:
/// * [id] 
/// * [text] 
/// * [media] 
/// * [temperatureC] 
/// * [temperatureF] 
/// * [minutes] 
/// * [timeKind] 
/// * [timers] 
/// * [ingredientIds] 
@BuiltValue()
abstract class Step implements Built<Step, StepBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'media')
  MediaRef? get media;

  @BuiltValueField(wireName: r'temperature_c')
  String? get temperatureC;

  @BuiltValueField(wireName: r'temperature_f')
  String? get temperatureF;

  @BuiltValueField(wireName: r'minutes')
  int? get minutes;

  @BuiltValueField(wireName: r'time_kind')
  StepTimeKindEnum? get timeKind;
  // enum timeKindEnum {  prep,  cook,  rest,  };

  @BuiltValueField(wireName: r'timers')
  BuiltList<Timer> get timers;

  @BuiltValueField(wireName: r'ingredient_ids')
  BuiltList<String> get ingredientIds;

  Step._();

  factory Step([void updates(StepBuilder b)]) = _$Step;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StepBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Step> get serializer => _$StepSerializer();
}

class _$StepSerializer implements PrimitiveSerializer<Step> {
  @override
  final Iterable<Type> types = const [Step, _$Step];

  @override
  final String wireName = r'Step';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Step object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    yield r'media';
    yield object.media == null ? null : serializers.serialize(
      object.media,
      specifiedType: const FullType.nullable(MediaRef),
    );
    yield r'temperature_c';
    yield object.temperatureC == null ? null : serializers.serialize(
      object.temperatureC,
      specifiedType: const FullType.nullable(String),
    );
    yield r'temperature_f';
    yield object.temperatureF == null ? null : serializers.serialize(
      object.temperatureF,
      specifiedType: const FullType.nullable(String),
    );
    yield r'minutes';
    yield object.minutes == null ? null : serializers.serialize(
      object.minutes,
      specifiedType: const FullType.nullable(int),
    );
    yield r'time_kind';
    yield object.timeKind == null ? null : serializers.serialize(
      object.timeKind,
      specifiedType: const FullType.nullable(StepTimeKindEnum),
    );
    yield r'timers';
    yield serializers.serialize(
      object.timers,
      specifiedType: const FullType(BuiltList, [FullType(Timer)]),
    );
    yield r'ingredient_ids';
    yield serializers.serialize(
      object.ingredientIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Step object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StepBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'media':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MediaRef),
          ) as MediaRef?;
          if (valueDes == null) continue;
          result.media.replace(valueDes);
          break;
        case r'temperature_c':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.temperatureC = valueDes;
          break;
        case r'temperature_f':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.temperatureF = valueDes;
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
            specifiedType: const FullType.nullable(StepTimeKindEnum),
          ) as StepTimeKindEnum?;
          if (valueDes == null) continue;
          result.timeKind = valueDes;
          break;
        case r'timers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Timer)]),
          ) as BuiltList<Timer>;
          result.timers.replace(valueDes);
          break;
        case r'ingredient_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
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
  Step deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StepBuilder();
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

class StepTimeKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'prep')
  static const StepTimeKindEnum prep = _$stepTimeKindEnum_prep;
  @BuiltValueEnumConst(wireName: r'cook')
  static const StepTimeKindEnum cook = _$stepTimeKindEnum_cook;
  @BuiltValueEnumConst(wireName: r'rest')
  static const StepTimeKindEnum rest = _$stepTimeKindEnum_rest;

  static Serializer<StepTimeKindEnum> get serializer => _$stepTimeKindEnumSerializer;

  const StepTimeKindEnum._(String name): super(name);

  static BuiltSet<StepTimeKindEnum> get values => _$stepTimeKindEnumValues;
  static StepTimeKindEnum valueOf(String name) => _$stepTimeKindEnumValueOf(name);
}

