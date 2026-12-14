//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/quantity.dart';
import 'package:crispai_api/src/model/ingredient_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parsed_ingredient.g.dart';

/// ParsedIngredient
///
/// Properties:
/// * [section] 
/// * [rawText] 
/// * [quantity] 
/// * [unitCode] 
/// * [name] 
/// * [note] 
/// * [optional] 
/// * [confidence] 
/// * [ingredient] 
@BuiltValue()
abstract class ParsedIngredient implements Built<ParsedIngredient, ParsedIngredientBuilder> {
  @BuiltValueField(wireName: r'section')
  String? get section;

  @BuiltValueField(wireName: r'raw_text')
  String get rawText;

  @BuiltValueField(wireName: r'quantity')
  Quantity? get quantity;

  @BuiltValueField(wireName: r'unit_code')
  String? get unitCode;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'optional')
  bool get optional;

  @BuiltValueField(wireName: r'confidence')
  num get confidence;

  @BuiltValueField(wireName: r'ingredient')
  IngredientRef? get ingredient;

  ParsedIngredient._();

  factory ParsedIngredient([void updates(ParsedIngredientBuilder b)]) = _$ParsedIngredient;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParsedIngredientBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParsedIngredient> get serializer => _$ParsedIngredientSerializer();
}

class _$ParsedIngredientSerializer implements PrimitiveSerializer<ParsedIngredient> {
  @override
  final Iterable<Type> types = const [ParsedIngredient, _$ParsedIngredient];

  @override
  final String wireName = r'ParsedIngredient';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParsedIngredient object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.section != null) {
      yield r'section';
      yield serializers.serialize(
        object.section,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'raw_text';
    yield serializers.serialize(
      object.rawText,
      specifiedType: const FullType(String),
    );
    yield r'quantity';
    yield object.quantity == null ? null : serializers.serialize(
      object.quantity,
      specifiedType: const FullType.nullable(Quantity),
    );
    yield r'unit_code';
    yield object.unitCode == null ? null : serializers.serialize(
      object.unitCode,
      specifiedType: const FullType.nullable(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'note';
    yield object.note == null ? null : serializers.serialize(
      object.note,
      specifiedType: const FullType.nullable(String),
    );
    yield r'optional';
    yield serializers.serialize(
      object.optional,
      specifiedType: const FullType(bool),
    );
    yield r'confidence';
    yield serializers.serialize(
      object.confidence,
      specifiedType: const FullType(num),
    );
    if (object.ingredient != null) {
      yield r'ingredient';
      yield serializers.serialize(
        object.ingredient,
        specifiedType: const FullType.nullable(IngredientRef),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ParsedIngredient object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParsedIngredientBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'section':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.section = valueDes;
          break;
        case r'raw_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.rawText = valueDes;
          break;
        case r'quantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Quantity),
          ) as Quantity?;
          if (valueDes == null) continue;
          result.quantity.replace(valueDes);
          break;
        case r'unit_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.unitCode = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'optional':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.optional = valueDes;
          break;
        case r'confidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.confidence = valueDes;
          break;
        case r'ingredient':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IngredientRef),
          ) as IngredientRef?;
          if (valueDes == null) continue;
          result.ingredient.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ParsedIngredient deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParsedIngredientBuilder();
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

