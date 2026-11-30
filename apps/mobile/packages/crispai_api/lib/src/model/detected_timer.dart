//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'detected_timer.g.dart';

/// DetectedTimer
///
/// Properties:
/// * [durationSeconds] 
/// * [maxSeconds] 
/// * [start] 
/// * [end] 
/// * [text] 
@BuiltValue()
abstract class DetectedTimer implements Built<DetectedTimer, DetectedTimerBuilder> {
  @BuiltValueField(wireName: r'duration_seconds')
  int get durationSeconds;

  @BuiltValueField(wireName: r'max_seconds')
  int? get maxSeconds;

  @BuiltValueField(wireName: r'start')
  int get start;

  @BuiltValueField(wireName: r'end')
  int get end;

  @BuiltValueField(wireName: r'text')
  String get text;

  DetectedTimer._();

  factory DetectedTimer([void updates(DetectedTimerBuilder b)]) = _$DetectedTimer;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DetectedTimerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DetectedTimer> get serializer => _$DetectedTimerSerializer();
}

class _$DetectedTimerSerializer implements PrimitiveSerializer<DetectedTimer> {
  @override
  final Iterable<Type> types = const [DetectedTimer, _$DetectedTimer];

  @override
  final String wireName = r'DetectedTimer';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DetectedTimer object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'duration_seconds';
    yield serializers.serialize(
      object.durationSeconds,
      specifiedType: const FullType(int),
    );
    yield r'max_seconds';
    yield object.maxSeconds == null ? null : serializers.serialize(
      object.maxSeconds,
      specifiedType: const FullType.nullable(int),
    );
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(int),
    );
    yield r'end';
    yield serializers.serialize(
      object.end,
      specifiedType: const FullType(int),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DetectedTimer object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DetectedTimerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'duration_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.durationSeconds = valueDes;
          break;
        case r'max_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.maxSeconds = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.end = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DetectedTimer deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DetectedTimerBuilder();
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

