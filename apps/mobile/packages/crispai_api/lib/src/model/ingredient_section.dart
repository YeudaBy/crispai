//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/ingredient_line.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_section.g.dart';

/// IngredientSection
///
/// Properties:
/// * [id] 
/// * [title] 
/// * [items] 
@BuiltValue()
abstract class IngredientSection implements Built<IngredientSection, IngredientSectionBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'title')
  String? get title;

  @BuiltValueField(wireName: r'items')
  BuiltList<IngredientLine> get items;

  IngredientSection._();

  factory IngredientSection([void updates(IngredientSectionBuilder b)]) = _$IngredientSection;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientSectionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientSection> get serializer => _$IngredientSectionSerializer();
}

class _$IngredientSectionSerializer implements PrimitiveSerializer<IngredientSection> {
  @override
  final Iterable<Type> types = const [IngredientSection, _$IngredientSection];

  @override
  final String wireName = r'IngredientSection';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientSection object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield object.title == null ? null : serializers.serialize(
      object.title,
      specifiedType: const FullType.nullable(String),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(IngredientLine)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientSection object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientSectionBuilder result,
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
            specifiedType: const FullType(BuiltList, [FullType(IngredientLine)]),
          ) as BuiltList<IngredientLine>;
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
  IngredientSection deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientSectionBuilder();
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

