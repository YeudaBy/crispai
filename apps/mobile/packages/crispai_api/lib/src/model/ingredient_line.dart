//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/quantity.dart';
import 'package:crispai_api/src/model/ingredient_ref.dart';
import 'package:crispai_api/src/model/unit_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_line.g.dart';

/// IngredientLine
///
/// Properties:
/// * [id] 
/// * [quantity] 
/// * [unit] 
/// * [unitText] 
/// * [name] 
/// * [note] 
/// * [optional] 
/// * [rawText] 
/// * [ingredientId] 
/// * [ingredient] 
/// * [matchSource] 
/// * [parseConfidence] 
/// * [display] - Ready-to-show line, e.g. \"1½ cups flour, sifted\".
@BuiltValue()
abstract class IngredientLine implements Built<IngredientLine, IngredientLineBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'quantity')
  Quantity? get quantity;

  @BuiltValueField(wireName: r'unit')
  UnitRef? get unit;

  @BuiltValueField(wireName: r'unit_text')
  String? get unitText;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'optional')
  bool get optional;

  @BuiltValueField(wireName: r'raw_text')
  String get rawText;

  @BuiltValueField(wireName: r'ingredient_id')
  String? get ingredientId;

  @BuiltValueField(wireName: r'ingredient')
  IngredientRef? get ingredient;

  @BuiltValueField(wireName: r'match_source')
  IngredientLineMatchSourceEnum? get matchSource;
  // enum matchSourceEnum {  author,  auto,  none,  };

  @BuiltValueField(wireName: r'parse_confidence')
  num? get parseConfidence;

  /// Ready-to-show line, e.g. \"1½ cups flour, sifted\".
  @BuiltValueField(wireName: r'display')
  String get display;

  IngredientLine._();

  factory IngredientLine([void updates(IngredientLineBuilder b)]) = _$IngredientLine;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientLineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientLine> get serializer => _$IngredientLineSerializer();
}

class _$IngredientLineSerializer implements PrimitiveSerializer<IngredientLine> {
  @override
  final Iterable<Type> types = const [IngredientLine, _$IngredientLine];

  @override
  final String wireName = r'IngredientLine';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientLine object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'quantity';
    yield object.quantity == null ? null : serializers.serialize(
      object.quantity,
      specifiedType: const FullType.nullable(Quantity),
    );
    yield r'unit';
    yield object.unit == null ? null : serializers.serialize(
      object.unit,
      specifiedType: const FullType.nullable(UnitRef),
    );
    yield r'unit_text';
    yield object.unitText == null ? null : serializers.serialize(
      object.unitText,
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
    yield r'raw_text';
    yield serializers.serialize(
      object.rawText,
      specifiedType: const FullType(String),
    );
    yield r'ingredient_id';
    yield object.ingredientId == null ? null : serializers.serialize(
      object.ingredientId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'ingredient';
    yield object.ingredient == null ? null : serializers.serialize(
      object.ingredient,
      specifiedType: const FullType.nullable(IngredientRef),
    );
    yield r'match_source';
    yield object.matchSource == null ? null : serializers.serialize(
      object.matchSource,
      specifiedType: const FullType.nullable(IngredientLineMatchSourceEnum),
    );
    yield r'parse_confidence';
    yield object.parseConfidence == null ? null : serializers.serialize(
      object.parseConfidence,
      specifiedType: const FullType.nullable(num),
    );
    yield r'display';
    yield serializers.serialize(
      object.display,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientLine object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientLineBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'quantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Quantity),
          ) as Quantity?;
          if (valueDes == null) continue;
          result.quantity.replace(valueDes);
          break;
        case r'unit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UnitRef),
          ) as UnitRef?;
          if (valueDes == null) continue;
          result.unit.replace(valueDes);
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
            specifiedType: const FullType(String),
          ) as String;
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
        case r'ingredient':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IngredientRef),
          ) as IngredientRef?;
          if (valueDes == null) continue;
          result.ingredient.replace(valueDes);
          break;
        case r'match_source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IngredientLineMatchSourceEnum),
          ) as IngredientLineMatchSourceEnum?;
          if (valueDes == null) continue;
          result.matchSource = valueDes;
          break;
        case r'parse_confidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.parseConfidence = valueDes;
          break;
        case r'display':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.display = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientLine deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientLineBuilder();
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

class IngredientLineMatchSourceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'author')
  static const IngredientLineMatchSourceEnum author = _$ingredientLineMatchSourceEnum_author;
  @BuiltValueEnumConst(wireName: r'auto')
  static const IngredientLineMatchSourceEnum auto = _$ingredientLineMatchSourceEnum_auto;
  @BuiltValueEnumConst(wireName: r'none')
  static const IngredientLineMatchSourceEnum none = _$ingredientLineMatchSourceEnum_none;

  static Serializer<IngredientLineMatchSourceEnum> get serializer => _$ingredientLineMatchSourceEnumSerializer;

  const IngredientLineMatchSourceEnum._(String name): super(name);

  static BuiltSet<IngredientLineMatchSourceEnum> get values => _$ingredientLineMatchSourceEnumValues;
  static IngredientLineMatchSourceEnum valueOf(String name) => _$ingredientLineMatchSourceEnumValueOf(name);
}

