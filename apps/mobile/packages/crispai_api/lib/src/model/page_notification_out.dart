//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/notification_out.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_notification_out.g.dart';

/// PageNotificationOut
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageNotificationOut implements Built<PageNotificationOut, PageNotificationOutBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<NotificationOut> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageNotificationOut._();

  factory PageNotificationOut([void updates(PageNotificationOutBuilder b)]) = _$PageNotificationOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageNotificationOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageNotificationOut> get serializer => _$PageNotificationOutSerializer();
}

class _$PageNotificationOutSerializer implements PrimitiveSerializer<PageNotificationOut> {
  @override
  final Iterable<Type> types = const [PageNotificationOut, _$PageNotificationOut];

  @override
  final String wireName = r'PageNotificationOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageNotificationOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(NotificationOut)]),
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
    PageNotificationOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageNotificationOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(NotificationOut)]),
          ) as BuiltList<NotificationOut>;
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
  PageNotificationOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageNotificationOutBuilder();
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

