//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'quiet_hours.g.dart';

/// No pushes between `start` and `end` (local time in `time_zone`). Pushes due in that window are sent when it ends; the in-app list is not affected.
///
/// Properties:
/// * [enabled] 
/// * [start] - HH:MM, 24-hour clock.
/// * [end] - HH:MM, 24-hour clock. May be earlier than `start`.
/// * [timeZone] - IANA time zone name.
@BuiltValue()
abstract class QuietHours implements Built<QuietHours, QuietHoursBuilder> {
  @BuiltValueField(wireName: r'enabled')
  bool? get enabled;

  /// HH:MM, 24-hour clock.
  @BuiltValueField(wireName: r'start')
  String? get start;

  /// HH:MM, 24-hour clock. May be earlier than `start`.
  @BuiltValueField(wireName: r'end')
  String? get end;

  /// IANA time zone name.
  @BuiltValueField(wireName: r'time_zone')
  String? get timeZone;

  QuietHours._();

  factory QuietHours([void updates(QuietHoursBuilder b)]) = _$QuietHours;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(QuietHoursBuilder b) => b
      ..enabled = false
      ..start = '22:00'
      ..end = '08:00'
      ..timeZone = 'Asia/Jerusalem';

  @BuiltValueSerializer(custom: true)
  static Serializer<QuietHours> get serializer => _$QuietHoursSerializer();
}

class _$QuietHoursSerializer implements PrimitiveSerializer<QuietHours> {
  @override
  final Iterable<Type> types = const [QuietHours, _$QuietHours];

  @override
  final String wireName = r'QuietHours';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    QuietHours object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.enabled != null) {
      yield r'enabled';
      yield serializers.serialize(
        object.enabled,
        specifiedType: const FullType(bool),
      );
    }
    if (object.start != null) {
      yield r'start';
      yield serializers.serialize(
        object.start,
        specifiedType: const FullType(String),
      );
    }
    if (object.end != null) {
      yield r'end';
      yield serializers.serialize(
        object.end,
        specifiedType: const FullType(String),
      );
    }
    if (object.timeZone != null) {
      yield r'time_zone';
      yield serializers.serialize(
        object.timeZone,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    QuietHours object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required QuietHoursBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.end = valueDes;
          break;
        case r'time_zone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timeZone = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  QuietHours deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = QuietHoursBuilder();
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

