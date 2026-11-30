//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/ingredient_line_in_id.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/ingredient_line_in.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_section_in.g.dart';

/// IngredientSectionIn
///
/// Properties:
/// * [id] 
/// * [title] 
/// * [items] 
@BuiltValue()
abstract class IngredientSectionIn implements Built<IngredientSectionIn, IngredientSectionInBuilder> {
  @BuiltValueField(wireName: r'id')
  IngredientLineInId? get id;

  @BuiltValueField(wireName: r'title')
  String? get title;

  @BuiltValueField(wireName: r'items')
  BuiltList<IngredientLineIn>? get items;

  IngredientSectionIn._();

  factory IngredientSectionIn([void updates(IngredientSectionInBuilder b)]) = _$IngredientSectionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientSectionInBuilder b) => b
      ..items = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientSectionIn> get serializer => _$IngredientSectionInSerializer();
}

class _$IngredientSectionInSerializer implements PrimitiveSerializer<IngredientSectionIn> {
  @override
  final Iterable<Type> types = const [IngredientSectionIn, _$IngredientSectionIn];

  @override
  final String wireName = r'IngredientSectionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientSectionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType.nullable(IngredientLineInId),
      );
    }
    if (object.title != null) {
      yield r'title';
      yield serializers.serialize(
        object.title,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(IngredientLineIn)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientSectionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientSectionInBuilder result,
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
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.title = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IngredientLineIn)]),
          ) as BuiltList<IngredientLineIn>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientSectionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientSectionInBuilder();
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

