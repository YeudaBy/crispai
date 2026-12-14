//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ingredient_category_out.g.dart';

/// IngredientCategoryOut
///
/// Properties:
/// * [code] 
/// * [name] 
/// * [imageUrl] 
@BuiltValue()
abstract class IngredientCategoryOut implements Built<IngredientCategoryOut, IngredientCategoryOutBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'image_url')
  String? get imageUrl;

  IngredientCategoryOut._();

  factory IngredientCategoryOut([void updates(IngredientCategoryOutBuilder b)]) = _$IngredientCategoryOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IngredientCategoryOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IngredientCategoryOut> get serializer => _$IngredientCategoryOutSerializer();
}

class _$IngredientCategoryOutSerializer implements PrimitiveSerializer<IngredientCategoryOut> {
  @override
  final Iterable<Type> types = const [IngredientCategoryOut, _$IngredientCategoryOut];

  @override
  final String wireName = r'IngredientCategoryOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IngredientCategoryOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'image_url';
    yield object.imageUrl == null ? null : serializers.serialize(
      object.imageUrl,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IngredientCategoryOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IngredientCategoryOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'image_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.imageUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IngredientCategoryOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IngredientCategoryOutBuilder();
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

