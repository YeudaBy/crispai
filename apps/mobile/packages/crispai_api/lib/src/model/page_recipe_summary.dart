//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/recipe_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_recipe_summary.g.dart';

/// PageRecipeSummary
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageRecipeSummary implements Built<PageRecipeSummary, PageRecipeSummaryBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<RecipeSummary> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageRecipeSummary._();

  factory PageRecipeSummary([void updates(PageRecipeSummaryBuilder b)]) = _$PageRecipeSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageRecipeSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageRecipeSummary> get serializer => _$PageRecipeSummarySerializer();
}

class _$PageRecipeSummarySerializer implements PrimitiveSerializer<PageRecipeSummary> {
  @override
  final Iterable<Type> types = const [PageRecipeSummary, _$PageRecipeSummary];

  @override
  final String wireName = r'PageRecipeSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageRecipeSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(RecipeSummary)]),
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
    PageRecipeSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageRecipeSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RecipeSummary)]),
          ) as BuiltList<RecipeSummary>;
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
  PageRecipeSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageRecipeSummaryBuilder();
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

