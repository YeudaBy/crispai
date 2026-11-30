//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parse_ingredients_in.g.dart';

/// ParseIngredientsIn
///
/// Properties:
/// * [text] 
@BuiltValue()
abstract class ParseIngredientsIn implements Built<ParseIngredientsIn, ParseIngredientsInBuilder> {
  @BuiltValueField(wireName: r'text')
  String get text;

  ParseIngredientsIn._();

  factory ParseIngredientsIn([void updates(ParseIngredientsInBuilder b)]) = _$ParseIngredientsIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParseIngredientsInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParseIngredientsIn> get serializer => _$ParseIngredientsInSerializer();
}

class _$ParseIngredientsInSerializer implements PrimitiveSerializer<ParseIngredientsIn> {
  @override
  final Iterable<Type> types = const [ParseIngredientsIn, _$ParseIngredientsIn];

  @override
  final String wireName = r'ParseIngredientsIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParseIngredientsIn object, {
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
    ParseIngredientsIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParseIngredientsInBuilder result,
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
  ParseIngredientsIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParseIngredientsInBuilder();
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

