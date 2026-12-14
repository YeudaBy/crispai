//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'unsubscribe_in.g.dart';

/// UnsubscribeIn
///
/// Properties:
/// * [token] - From the link in a notification email.
/// * [what] - `notifications`: stop every notification email. `announcements`: stop announcement emails.
@BuiltValue()
abstract class UnsubscribeIn implements Built<UnsubscribeIn, UnsubscribeInBuilder> {
  /// From the link in a notification email.
  @BuiltValueField(wireName: r'token')
  String get token;

  /// `notifications`: stop every notification email. `announcements`: stop announcement emails.
  @BuiltValueField(wireName: r'what')
  UnsubscribeInWhatEnum? get what;
  // enum whatEnum {  notifications,  announcements,  };

  UnsubscribeIn._();

  factory UnsubscribeIn([void updates(UnsubscribeInBuilder b)]) = _$UnsubscribeIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UnsubscribeInBuilder b) => b
      ..what = UnsubscribeInWhatEnum.valueOf('notifications');

  @BuiltValueSerializer(custom: true)
  static Serializer<UnsubscribeIn> get serializer => _$UnsubscribeInSerializer();
}

class _$UnsubscribeInSerializer implements PrimitiveSerializer<UnsubscribeIn> {
  @override
  final Iterable<Type> types = const [UnsubscribeIn, _$UnsubscribeIn];

  @override
  final String wireName = r'UnsubscribeIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UnsubscribeIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
    if (object.what != null) {
      yield r'what';
      yield serializers.serialize(
        object.what,
        specifiedType: const FullType(UnsubscribeInWhatEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UnsubscribeIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UnsubscribeInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        case r'what':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UnsubscribeInWhatEnum),
          ) as UnsubscribeInWhatEnum;
          result.what = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UnsubscribeIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UnsubscribeInBuilder();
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

class UnsubscribeInWhatEnum extends EnumClass {

  /// `notifications`: stop every notification email. `announcements`: stop announcement emails.
  @BuiltValueEnumConst(wireName: r'notifications')
  static const UnsubscribeInWhatEnum notifications = _$unsubscribeInWhatEnum_notifications;
  /// `notifications`: stop every notification email. `announcements`: stop announcement emails.
  @BuiltValueEnumConst(wireName: r'announcements')
  static const UnsubscribeInWhatEnum announcements = _$unsubscribeInWhatEnum_announcements;

  static Serializer<UnsubscribeInWhatEnum> get serializer => _$unsubscribeInWhatEnumSerializer;

  const UnsubscribeInWhatEnum._(String name): super(name);

  static BuiltSet<UnsubscribeInWhatEnum> get values => _$unsubscribeInWhatEnumValues;
  static UnsubscribeInWhatEnum valueOf(String name) => _$unsubscribeInWhatEnumValueOf(name);
}

