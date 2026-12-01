//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shopping_item_in.g.dart';

/// ShoppingItemIn
///
/// Properties:
/// * [text] - What to buy, e.g. \"2 כוסות קמח\".
/// * [recipeId] 
@BuiltValue()
abstract class ShoppingItemIn implements Built<ShoppingItemIn, ShoppingItemInBuilder> {
  /// What to buy, e.g. \"2 כוסות קמח\".
  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'recipe_id')
  String? get recipeId;

  ShoppingItemIn._();

  factory ShoppingItemIn([void updates(ShoppingItemInBuilder b)]) = _$ShoppingItemIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ShoppingItemInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ShoppingItemIn> get serializer => _$ShoppingItemInSerializer();
}

class _$ShoppingItemInSerializer implements PrimitiveSerializer<ShoppingItemIn> {
  @override
  final Iterable<Type> types = const [ShoppingItemIn, _$ShoppingItemIn];

  @override
  final String wireName = r'ShoppingItemIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ShoppingItemIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    if (object.recipeId != null) {
      yield r'recipe_id';
      yield serializers.serialize(
        object.recipeId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ShoppingItemIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ShoppingItemInBuilder result,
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
        case r'recipe_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recipeId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ShoppingItemIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ShoppingItemInBuilder();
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

