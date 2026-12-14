//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/allergen_out.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/ingredient_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_detail.g.dart';

/// IngredientDetail
///
/// Properties:
/// * [id] 
/// * [slug] 
/// * [name] 
/// * [namePlural] 
/// * [category] 
/// * [imageUrl] 
/// * [pending] - Added by you and waiting for staff approval. Only you see it until then.
/// * [parent] 
/// * [children] - Kinds of this ingredient.
/// * [aliases] - Other names people write, in any language.
/// * [allergens] 
/// * [defaultUnitCode] 
@BuiltValue()
abstract class IngredientDetail implements Built<IngredientDetail, IngredientDetailBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'slug')
  String get slug;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'name_plural')
  String? get namePlural;

  @BuiltValueField(wireName: r'category')
  String? get category;

  @BuiltValueField(wireName: r'image_url')
  String? get imageUrl;

  /// Added by you and waiting for staff approval. Only you see it until then.
  @BuiltValueField(wireName: r'pending')
  bool? get pending;

  @BuiltValueField(wireName: r'parent')
  IngredientRef? get parent;

  /// Kinds of this ingredient.
  @BuiltValueField(wireName: r'children')
  BuiltList<IngredientRef> get children;

  /// Other names people write, in any language.
  @BuiltValueField(wireName: r'aliases')
  BuiltList<String> get aliases;

  @BuiltValueField(wireName: r'allergens')
  BuiltList<AllergenOut> get allergens;

  @BuiltValueField(wireName: r'default_unit_code')
  String? get defaultUnitCode;

  IngredientDetail._();

  factory IngredientDetail([void updates(IngredientDetailBuilder b)]) = _$IngredientDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientDetailBuilder b) => b
      ..pending = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientDetail> get serializer => _$IngredientDetailSerializer();
}

class _$IngredientDetailSerializer implements PrimitiveSerializer<IngredientDetail> {
  @override
  final Iterable<Type> types = const [IngredientDetail, _$IngredientDetail];

  @override
  final String wireName = r'IngredientDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'slug';
    yield serializers.serialize(
      object.slug,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'name_plural';
    yield object.namePlural == null ? null : serializers.serialize(
      object.namePlural,
      specifiedType: const FullType.nullable(String),
    );
    yield r'category';
    yield object.category == null ? null : serializers.serialize(
      object.category,
      specifiedType: const FullType.nullable(String),
    );
    yield r'image_url';
    yield object.imageUrl == null ? null : serializers.serialize(
      object.imageUrl,
      specifiedType: const FullType.nullable(String),
    );
    if (object.pending != null) {
      yield r'pending';
      yield serializers.serialize(
        object.pending,
        specifiedType: const FullType(bool),
      );
    }
    yield r'parent';
    yield object.parent == null ? null : serializers.serialize(
      object.parent,
      specifiedType: const FullType.nullable(IngredientRef),
    );
    yield r'children';
    yield serializers.serialize(
      object.children,
      specifiedType: const FullType(BuiltList, [FullType(IngredientRef)]),
    );
    yield r'aliases';
    yield serializers.serialize(
      object.aliases,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'allergens';
    yield serializers.serialize(
      object.allergens,
      specifiedType: const FullType(BuiltList, [FullType(AllergenOut)]),
    );
    yield r'default_unit_code';
    yield object.defaultUnitCode == null ? null : serializers.serialize(
      object.defaultUnitCode,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientDetailBuilder result,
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
        case r'slug':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.slug = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'name_plural':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.namePlural = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'image_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.imageUrl = valueDes;
          break;
        case r'pending':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.pending = valueDes;
          break;
        case r'parent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IngredientRef),
          ) as IngredientRef?;
          if (valueDes == null) continue;
          result.parent.replace(valueDes);
          break;
        case r'children':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IngredientRef)]),
          ) as BuiltList<IngredientRef>;
          result.children.replace(valueDes);
          break;
        case r'aliases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.aliases.replace(valueDes);
          break;
        case r'allergens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AllergenOut)]),
          ) as BuiltList<AllergenOut>;
          result.allergens.replace(valueDes);
          break;
        case r'default_unit_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.defaultUnitCode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientDetailBuilder();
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

