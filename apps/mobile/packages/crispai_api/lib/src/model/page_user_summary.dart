//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_user_summary.g.dart';

/// PageUserSummary
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageUserSummary implements Built<PageUserSummary, PageUserSummaryBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<UserSummary> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageUserSummary._();

  factory PageUserSummary([void updates(PageUserSummaryBuilder b)]) = _$PageUserSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageUserSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageUserSummary> get serializer => _$PageUserSummarySerializer();
}

class _$PageUserSummarySerializer implements PrimitiveSerializer<PageUserSummary> {
  @override
  final Iterable<Type> types = const [PageUserSummary, _$PageUserSummary];

  @override
  final String wireName = r'PageUserSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageUserSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(UserSummary)]),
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
    PageUserSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageUserSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(UserSummary)]),
          ) as BuiltList<UserSummary>;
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
  PageUserSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageUserSummaryBuilder();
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

