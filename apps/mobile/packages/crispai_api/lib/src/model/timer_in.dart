//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_line_in_id.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'timer_in.g.dart';

/// TimerIn
///
/// Properties:
/// * [id] 
/// * [label] 
/// * [durationSeconds] 
@BuiltValue()
abstract class TimerIn implements Built<TimerIn, TimerInBuilder> {
  @BuiltValueField(wireName: r'id')
  IngredientLineInId? get id;

  @BuiltValueField(wireName: r'label')
  String? get label;

  @BuiltValueField(wireName: r'duration_seconds')
  int get durationSeconds;

  TimerIn._();

  factory TimerIn([void updates(TimerInBuilder b)]) = _$TimerIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TimerInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TimerIn> get serializer => _$TimerInSerializer();
}

class _$TimerInSerializer implements PrimitiveSerializer<TimerIn> {
  @override
  final Iterable<Type> types = const [TimerIn, _$TimerIn];

  @override
  final String wireName = r'TimerIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TimerIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType.nullable(IngredientLineInId),
      );
    }
    if (object.label != null) {
      yield r'label';
      yield serializers.serialize(
        object.label,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'duration_seconds';
    yield serializers.serialize(
      object.durationSeconds,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TimerIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TimerInBuilder result,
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
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.label = valueDes;
          break;
        case r'duration_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.durationSeconds = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TimerIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TimerInBuilder();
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

