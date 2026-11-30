//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parse_timers_in.g.dart';

/// ParseTimersIn
///
/// Properties:
/// * [text] 
@BuiltValue()
abstract class ParseTimersIn implements Built<ParseTimersIn, ParseTimersInBuilder> {
  @BuiltValueField(wireName: r'text')
  String get text;

  ParseTimersIn._();

  factory ParseTimersIn([void updates(ParseTimersInBuilder b)]) = _$ParseTimersIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParseTimersInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParseTimersIn> get serializer => _$ParseTimersInSerializer();
}

class _$ParseTimersInSerializer implements PrimitiveSerializer<ParseTimersIn> {
  @override
  final Iterable<Type> types = const [ParseTimersIn, _$ParseTimersIn];

  @override
  final String wireName = r'ParseTimersIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParseTimersIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ParseTimersIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParseTimersInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  ParseTimersIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParseTimersInBuilder();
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

