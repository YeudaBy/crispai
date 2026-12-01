//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/shopping_item_in.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shopping_items_in.g.dart';

/// ShoppingItemsIn
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class ShoppingItemsIn implements Built<ShoppingItemsIn, ShoppingItemsInBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<ShoppingItemIn> get items;

  ShoppingItemsIn._();

  factory ShoppingItemsIn([void updates(ShoppingItemsInBuilder b)]) = _$ShoppingItemsIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ShoppingItemsInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ShoppingItemsIn> get serializer => _$ShoppingItemsInSerializer();
}

class _$ShoppingItemsInSerializer implements PrimitiveSerializer<ShoppingItemsIn> {
  @override
  final Iterable<Type> types = const [ShoppingItemsIn, _$ShoppingItemsIn];

  @override
  final String wireName = r'ShoppingItemsIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ShoppingItemsIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(ShoppingItemIn)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ShoppingItemsIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ShoppingItemsInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ShoppingItemIn)]),
          ) as BuiltList<ShoppingItemIn>;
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
  ShoppingItemsIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ShoppingItemsInBuilder();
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

