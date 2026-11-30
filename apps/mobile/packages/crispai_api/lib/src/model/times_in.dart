//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'times_in.g.dart';

/// TimesIn
///
/// Properties:
/// * [prepMinutes] 
/// * [cookMinutes] 
/// * [restMinutes] 
@BuiltValue()
abstract class TimesIn implements Built<TimesIn, TimesInBuilder> {
  @BuiltValueField(wireName: r'prep_minutes')
  int? get prepMinutes;

  @BuiltValueField(wireName: r'cook_minutes')
  int? get cookMinutes;

  @BuiltValueField(wireName: r'rest_minutes')
  int? get restMinutes;

  TimesIn._();

  factory TimesIn([void updates(TimesInBuilder b)]) = _$TimesIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TimesInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TimesIn> get serializer => _$TimesInSerializer();
}

class _$TimesInSerializer implements PrimitiveSerializer<TimesIn> {
  @override
  final Iterable<Type> types = const [TimesIn, _$TimesIn];

  @override
  final String wireName = r'TimesIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TimesIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.prepMinutes != null) {
      yield r'prep_minutes';
      yield serializers.serialize(
        object.prepMinutes,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.cookMinutes != null) {
      yield r'cook_minutes';
      yield serializers.serialize(
        object.cookMinutes,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.restMinutes != null) {
      yield r'rest_minutes';
      yield serializers.serialize(
        object.restMinutes,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TimesIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TimesInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'prep_minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.prepMinutes = valueDes;
          break;
        case r'cook_minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.cookMinutes = valueDes;
          break;
        case r'rest_minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.restMinutes = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TimesIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TimesInBuilder();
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

