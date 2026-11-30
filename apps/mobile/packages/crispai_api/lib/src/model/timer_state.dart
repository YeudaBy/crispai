//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'timer_state.g.dart';

/// TimerState
///
/// Properties:
/// * [timerId] 
/// * [startedAt] 
/// * [pausedRemaining] 
@BuiltValue()
abstract class TimerState implements Built<TimerState, TimerStateBuilder> {
  @BuiltValueField(wireName: r'timer_id')
  String get timerId;

  @BuiltValueField(wireName: r'started_at')
  DateTime? get startedAt;

  @BuiltValueField(wireName: r'paused_remaining')
  int? get pausedRemaining;

  TimerState._();

  factory TimerState([void updates(TimerStateBuilder b)]) = _$TimerState;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TimerStateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TimerState> get serializer => _$TimerStateSerializer();
}

class _$TimerStateSerializer implements PrimitiveSerializer<TimerState> {
  @override
  final Iterable<Type> types = const [TimerState, _$TimerState];

  @override
  final String wireName = r'TimerState';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TimerState object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'timer_id';
    yield serializers.serialize(
      object.timerId,
      specifiedType: const FullType(String),
    );
    if (object.startedAt != null) {
      yield r'started_at';
      yield serializers.serialize(
        object.startedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.pausedRemaining != null) {
      yield r'paused_remaining';
      yield serializers.serialize(
        object.pausedRemaining,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TimerState object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TimerStateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'timer_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timerId = valueDes;
          break;
        case r'started_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.startedAt = valueDes;
          break;
        case r'paused_remaining':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.pausedRemaining = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TimerState deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TimerStateBuilder();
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

