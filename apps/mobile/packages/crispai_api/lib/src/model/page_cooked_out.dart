//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/cooked_out.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_cooked_out.g.dart';

/// PageCookedOut
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageCookedOut implements Built<PageCookedOut, PageCookedOutBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<CookedOut> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageCookedOut._();

  factory PageCookedOut([void updates(PageCookedOutBuilder b)]) = _$PageCookedOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageCookedOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageCookedOut> get serializer => _$PageCookedOutSerializer();
}

class _$PageCookedOutSerializer implements PrimitiveSerializer<PageCookedOut> {
  @override
  final Iterable<Type> types = const [PageCookedOut, _$PageCookedOut];

  @override
  final String wireName = r'PageCookedOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageCookedOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(CookedOut)]),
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
    PageCookedOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageCookedOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CookedOut)]),
          ) as BuiltList<CookedOut>;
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
  PageCookedOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageCookedOutBuilder();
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

