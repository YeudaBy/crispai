//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notifications_read_in.g.dart';

/// NotificationsReadIn
///
/// Properties:
/// * [ids] 
@BuiltValue()
abstract class NotificationsReadIn implements Built<NotificationsReadIn, NotificationsReadInBuilder> {
  @BuiltValueField(wireName: r'ids')
  BuiltList<String>? get ids;

  NotificationsReadIn._();

  factory NotificationsReadIn([void updates(NotificationsReadInBuilder b)]) = _$NotificationsReadIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationsReadInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationsReadIn> get serializer => _$NotificationsReadInSerializer();
}

class _$NotificationsReadInSerializer implements PrimitiveSerializer<NotificationsReadIn> {
  @override
  final Iterable<Type> types = const [NotificationsReadIn, _$NotificationsReadIn];

  @override
  final String wireName = r'NotificationsReadIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationsReadIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.ids != null) {
      yield r'ids';
      yield serializers.serialize(
        object.ids,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationsReadIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationsReadInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.ids.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NotificationsReadIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationsReadInBuilder();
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

