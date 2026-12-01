//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/ingredient_match.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_ingredient_match.g.dart';

/// PageIngredientMatch
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageIngredientMatch implements Built<PageIngredientMatch, PageIngredientMatchBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<IngredientMatch> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageIngredientMatch._();

  factory PageIngredientMatch([void updates(PageIngredientMatchBuilder b)]) = _$PageIngredientMatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageIngredientMatchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageIngredientMatch> get serializer => _$PageIngredientMatchSerializer();
}

class _$PageIngredientMatchSerializer implements PrimitiveSerializer<PageIngredientMatch> {
  @override
  final Iterable<Type> types = const [PageIngredientMatch, _$PageIngredientMatch];

  @override
  final String wireName = r'PageIngredientMatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageIngredientMatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(IngredientMatch)]),
    );
    yield r'next_cursor';
    yield object.nextCursor == null ? null : serializers.serialize(
      object.nextCursor,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PageIngredientMatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageIngredientMatchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IngredientMatch)]),
          ) as BuiltList<IngredientMatch>;
          result.items.replace(valueDes);
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PageIngredientMatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageIngredientMatchBuilder();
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

