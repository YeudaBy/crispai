//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'times.g.dart';

/// Times
///
/// Properties:
/// * [prepMinutes] 
/// * [cookMinutes] 
/// * [restMinutes] 
/// * [totalMinutes] 
@BuiltValue()
abstract class Times implements Built<Times, TimesBuilder> {
  @BuiltValueField(wireName: r'prep_minutes')
  int? get prepMinutes;

  @BuiltValueField(wireName: r'cook_minutes')
  int? get cookMinutes;

  @BuiltValueField(wireName: r'rest_minutes')
  int? get restMinutes;

  @BuiltValueField(wireName: r'total_minutes')
  int? get totalMinutes;

  Times._();

  factory Times([void updates(TimesBuilder b)]) = _$Times;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TimesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Times> get serializer => _$TimesSerializer();
}

class _$TimesSerializer implements PrimitiveSerializer<Times> {
  @override
  final Iterable<Type> types = const [Times, _$Times];

  @override
  final String wireName = r'Times';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Times object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'prep_minutes';
    yield object.prepMinutes == null ? null : serializers.serialize(
      object.prepMinutes,
      specifiedType: const FullType.nullable(int),
    );
    yield r'cook_minutes';
    yield object.cookMinutes == null ? null : serializers.serialize(
      object.cookMinutes,
      specifiedType: const FullType.nullable(int),
    );
    yield r'rest_minutes';
    yield object.restMinutes == null ? null : serializers.serialize(
      object.restMinutes,
      specifiedType: const FullType.nullable(int),
    );
    yield r'total_minutes';
    yield object.totalMinutes == null ? null : serializers.serialize(
      object.totalMinutes,
      specifiedType: const FullType.nullable(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Times object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TimesBuilder result,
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
        case r'total_minutes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.totalMinutes = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Times deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TimesBuilder();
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

