//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shopping_item_out.g.dart';

/// ShoppingItemOut
///
/// Properties:
/// * [id] 
/// * [text] 
/// * [recipeId] 
/// * [recipeTitle] 
/// * [checked] 
/// * [createdAt] 
@BuiltValue()
abstract class ShoppingItemOut implements Built<ShoppingItemOut, ShoppingItemOutBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'recipe_id')
  String? get recipeId;

  @BuiltValueField(wireName: r'recipe_title')
  String? get recipeTitle;

  @BuiltValueField(wireName: r'checked')
  bool get checked;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  ShoppingItemOut._();

  factory ShoppingItemOut([void updates(ShoppingItemOutBuilder b)]) = _$ShoppingItemOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ShoppingItemOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ShoppingItemOut> get serializer => _$ShoppingItemOutSerializer();
}

class _$ShoppingItemOutSerializer implements PrimitiveSerializer<ShoppingItemOut> {
  @override
  final Iterable<Type> types = const [ShoppingItemOut, _$ShoppingItemOut];

  @override
  final String wireName = r'ShoppingItemOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ShoppingItemOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    yield r'recipe_id';
    yield object.recipeId == null ? null : serializers.serialize(
      object.recipeId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'recipe_title';
    yield object.recipeTitle == null ? null : serializers.serialize(
      object.recipeTitle,
      specifiedType: const FullType.nullable(String),
    );
    yield r'checked';
    yield serializers.serialize(
      object.checked,
      specifiedType: const FullType(bool),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ShoppingItemOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ShoppingItemOutBuilder result,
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
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'recipe_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recipeId = valueDes;
          break;
        case r'recipe_title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recipeTitle = valueDes;
          break;
        case r'checked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.checked = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ShoppingItemOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ShoppingItemOutBuilder();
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

