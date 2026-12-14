//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'unsubscribe_out.g.dart';

/// UnsubscribeOut
///
/// Properties:
/// * [what] 
@BuiltValue()
abstract class UnsubscribeOut implements Built<UnsubscribeOut, UnsubscribeOutBuilder> {
  @BuiltValueField(wireName: r'what')
  UnsubscribeOutWhatEnum get what;
  // enum whatEnum {  notifications,  announcements,  };

  UnsubscribeOut._();

  factory UnsubscribeOut([void updates(UnsubscribeOutBuilder b)]) = _$UnsubscribeOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UnsubscribeOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UnsubscribeOut> get serializer => _$UnsubscribeOutSerializer();
}

class _$UnsubscribeOutSerializer implements PrimitiveSerializer<UnsubscribeOut> {
  @override
  final Iterable<Type> types = const [UnsubscribeOut, _$UnsubscribeOut];

  @override
  final String wireName = r'UnsubscribeOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UnsubscribeOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'what';
    yield serializers.serialize(
      object.what,
      specifiedType: const FullType(UnsubscribeOutWhatEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UnsubscribeOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UnsubscribeOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'what':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UnsubscribeOutWhatEnum),
          ) as UnsubscribeOutWhatEnum;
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
  UnsubscribeOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UnsubscribeOutBuilder();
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

class UnsubscribeOutWhatEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'notifications')
  static const UnsubscribeOutWhatEnum notifications = _$unsubscribeOutWhatEnum_notifications;
  @BuiltValueEnumConst(wireName: r'announcements')
  static const UnsubscribeOutWhatEnum announcements = _$unsubscribeOutWhatEnum_announcements;

  static Serializer<UnsubscribeOutWhatEnum> get serializer => _$unsubscribeOutWhatEnumSerializer;

  const UnsubscribeOutWhatEnum._(String name): super(name);

  static BuiltSet<UnsubscribeOutWhatEnum> get values => _$unsubscribeOutWhatEnumValues;
  static UnsubscribeOutWhatEnum valueOf(String name) => _$unsubscribeOutWhatEnumValueOf(name);
}

