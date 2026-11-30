//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/measurement_system.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scaling.g.dart';

/// Scaling
///
/// Properties:
/// * [servings] 
/// * [factor] 
/// * [system] 
@BuiltValue()
abstract class Scaling implements Built<Scaling, ScalingBuilder> {
  @BuiltValueField(wireName: r'servings')
  String get servings;

  @BuiltValueField(wireName: r'factor')
  String get factor;

  @BuiltValueField(wireName: r'system')
  MeasurementSystem? get system;
  // enum systemEnum {  metric,  imperial,  };

  Scaling._();

  factory Scaling([void updates(ScalingBuilder b)]) = _$Scaling;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScalingBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Scaling> get serializer => _$ScalingSerializer();
}

class _$ScalingSerializer implements PrimitiveSerializer<Scaling> {
  @override
  final Iterable<Type> types = const [Scaling, _$Scaling];

  @override
  final String wireName = r'Scaling';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Scaling object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'servings';
    yield serializers.serialize(
      object.servings,
      specifiedType: const FullType(String),
    );
    yield r'factor';
    yield serializers.serialize(
      object.factor,
      specifiedType: const FullType(String),
    );
    yield r'system';
    yield object.system == null ? null : serializers.serialize(
      object.system,
      specifiedType: const FullType.nullable(MeasurementSystem),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Scaling object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScalingBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'servings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.servings = valueDes;
          break;
        case r'factor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.factor = valueDes;
          break;
        case r'system':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MeasurementSystem),
          ) as MeasurementSystem?;
          if (valueDes == null) continue;
          result.system = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Scaling deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScalingBuilder();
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

