//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shopping_item_update.g.dart';

/// ShoppingItemUpdate
///
/// Properties:
/// * [checked] 
/// * [text] 
@BuiltValue()
abstract class ShoppingItemUpdate implements Built<ShoppingItemUpdate, ShoppingItemUpdateBuilder> {
  @BuiltValueField(wireName: r'checked')
  bool? get checked;

  @BuiltValueField(wireName: r'text')
  String? get text;

  ShoppingItemUpdate._();

  factory ShoppingItemUpdate([void updates(ShoppingItemUpdateBuilder b)]) = _$ShoppingItemUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ShoppingItemUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ShoppingItemUpdate> get serializer => _$ShoppingItemUpdateSerializer();
}

class _$ShoppingItemUpdateSerializer implements PrimitiveSerializer<ShoppingItemUpdate> {
  @override
  final Iterable<Type> types = const [ShoppingItemUpdate, _$ShoppingItemUpdate];

  @override
  final String wireName = r'ShoppingItemUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ShoppingItemUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.checked != null) {
      yield r'checked';
      yield serializers.serialize(
        object.checked,
        specifiedType: const FullType.nullable(bool),
      );
    }
    if (object.text != null) {
      yield r'text';
      yield serializers.serialize(
        object.text,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ShoppingItemUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ShoppingItemUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'checked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.checked = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ShoppingItemUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ShoppingItemUpdateBuilder();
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

