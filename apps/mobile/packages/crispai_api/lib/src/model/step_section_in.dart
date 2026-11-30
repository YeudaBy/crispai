//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_line_in_id.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/step_in.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'step_section_in.g.dart';

/// StepSectionIn
///
/// Properties:
/// * [id] 
/// * [title] 
/// * [steps] 
@BuiltValue()
abstract class StepSectionIn implements Built<StepSectionIn, StepSectionInBuilder> {
  @BuiltValueField(wireName: r'id')
  IngredientLineInId? get id;

  @BuiltValueField(wireName: r'title')
  String? get title;

  @BuiltValueField(wireName: r'steps')
  BuiltList<StepIn>? get steps;

  StepSectionIn._();

  factory StepSectionIn([void updates(StepSectionInBuilder b)]) = _$StepSectionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StepSectionInBuilder b) => b
      ..steps = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<StepSectionIn> get serializer => _$StepSectionInSerializer();
}

class _$StepSectionInSerializer implements PrimitiveSerializer<StepSectionIn> {
  @override
  final Iterable<Type> types = const [StepSectionIn, _$StepSectionIn];

  @override
  final String wireName = r'StepSectionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StepSectionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType.nullable(IngredientLineInId),
      );
    }
    if (object.title != null) {
      yield r'title';
      yield serializers.serialize(
        object.title,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.steps != null) {
      yield r'steps';
      yield serializers.serialize(
        object.steps,
        specifiedType: const FullType(BuiltList, [FullType(StepIn)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    StepSectionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StepSectionInBuilder result,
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
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.title = valueDes;
          break;
        case r'steps':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StepIn)]),
          ) as BuiltList<StepIn>;
          result.steps.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StepSectionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StepSectionInBuilder();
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

