//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_line_in_id.dart';
import 'package:crispai_api/src/model/quantity_in.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_line_in.g.dart';

/// IngredientLineIn
///
/// Properties:
/// * [id] 
/// * [quantity] 
/// * [unitCode] 
/// * [unitText] 
/// * [name] 
/// * [note] 
/// * [optional] 
/// * [rawText] 
/// * [ingredientId] 
/// * [unlinked] - The author removed the catalog link: leave this line without one.
/// * [parseConfidence] 
@BuiltValue()
abstract class IngredientLineIn implements Built<IngredientLineIn, IngredientLineInBuilder> {
  @BuiltValueField(wireName: r'id')
  IngredientLineInId? get id;

  @BuiltValueField(wireName: r'quantity')
  QuantityIn? get quantity;

  @BuiltValueField(wireName: r'unit_code')
  String? get unitCode;

  @BuiltValueField(wireName: r'unit_text')
  String? get unitText;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'optional')
  bool? get optional;

  @BuiltValueField(wireName: r'raw_text')
  String? get rawText;

  @BuiltValueField(wireName: r'ingredient_id')
  String? get ingredientId;

  /// The author removed the catalog link: leave this line without one.
  @BuiltValueField(wireName: r'unlinked')
  bool? get unlinked;

  @BuiltValueField(wireName: r'parse_confidence')
  num? get parseConfidence;

  IngredientLineIn._();

  factory IngredientLineIn([void updates(IngredientLineInBuilder b)]) = _$IngredientLineIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientLineInBuilder b) => b
      ..optional = false
      ..unlinked = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientLineIn> get serializer => _$IngredientLineInSerializer();
}

class _$IngredientLineInSerializer implements PrimitiveSerializer<IngredientLineIn> {
  @override
  final Iterable<Type> types = const [IngredientLineIn, _$IngredientLineIn];

  @override
  final String wireName = r'IngredientLineIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientLineIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType.nullable(IngredientLineInId),
      );
    }
    if (object.quantity != null) {
      yield r'quantity';
      yield serializers.serialize(
        object.quantity,
        specifiedType: const FullType.nullable(QuantityIn),
      );
    }
    if (object.unitCode != null) {
      yield r'unit_code';
      yield serializers.serialize(
        object.unitCode,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.unitText != null) {
      yield r'unit_text';
      yield serializers.serialize(
        object.unitText,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.optional != null) {
      yield r'optional';
      yield serializers.serialize(
        object.optional,
        specifiedType: const FullType(bool),
      );
    }
    if (object.rawText != null) {
      yield r'raw_text';
      yield serializers.serialize(
        object.rawText,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.ingredientId != null) {
      yield r'ingredient_id';
      yield serializers.serialize(
        object.ingredientId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.unlinked != null) {
      yield r'unlinked';
      yield serializers.serialize(
        object.unlinked,
        specifiedType: const FullType(bool),
      );
    }
    if (object.parseConfidence != null) {
      yield r'parse_confidence';
      yield serializers.serialize(
        object.parseConfidence,
        specifiedType: const FullType.nullable(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientLineIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientLineInBuilder result,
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
        case r'quantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(QuantityIn),
          ) as QuantityIn?;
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
        case r'unit_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.unitText = valueDes;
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
        case r'raw_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.rawText = valueDes;
          break;
        case r'ingredient_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ingredientId = valueDes;
          break;
        case r'unlinked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.unlinked = valueDes;
          break;
        case r'parse_confidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.parseConfidence = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientLineIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientLineInBuilder();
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

