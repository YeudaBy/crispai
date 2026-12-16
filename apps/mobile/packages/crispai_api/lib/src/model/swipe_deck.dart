//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/swipe_card.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'swipe_deck.g.dart';

/// SwipeDeck
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class SwipeDeck implements Built<SwipeDeck, SwipeDeckBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<SwipeCard> get items;

  SwipeDeck._();

  factory SwipeDeck([void updates(SwipeDeckBuilder b)]) = _$SwipeDeck;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SwipeDeckBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SwipeDeck> get serializer => _$SwipeDeckSerializer();
}

class _$SwipeDeckSerializer implements PrimitiveSerializer<SwipeDeck> {
  @override
  final Iterable<Type> types = const [SwipeDeck, _$SwipeDeck];

  @override
  final String wireName = r'SwipeDeck';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SwipeDeck object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(SwipeCard)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SwipeDeck object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SwipeDeckBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SwipeCard)]),
          ) as BuiltList<SwipeCard>;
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
  SwipeDeck deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SwipeDeckBuilder();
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

