//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/comment_out.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_comment_out.g.dart';

/// PageCommentOut
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageCommentOut implements Built<PageCommentOut, PageCommentOutBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<CommentOut> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageCommentOut._();

  factory PageCommentOut([void updates(PageCommentOutBuilder b)]) = _$PageCommentOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageCommentOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageCommentOut> get serializer => _$PageCommentOutSerializer();
}

class _$PageCommentOutSerializer implements PrimitiveSerializer<PageCommentOut> {
  @override
  final Iterable<Type> types = const [PageCommentOut, _$PageCommentOut];

  @override
  final String wireName = r'PageCommentOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageCommentOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(CommentOut)]),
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
    PageCommentOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageCommentOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CommentOut)]),
          ) as BuiltList<CommentOut>;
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
  PageCommentOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageCommentOutBuilder();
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

