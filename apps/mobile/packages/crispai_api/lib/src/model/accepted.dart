//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'accepted.g.dart';

/// Accepted
///
/// Properties:
/// * [status] 
@BuiltValue()
abstract class Accepted implements Built<Accepted, AcceptedBuilder> {
  @BuiltValueField(wireName: r'status')
  AcceptedStatusEnum? get status;
  // enum statusEnum {  accepted,  };

  Accepted._();

  factory Accepted([void updates(AcceptedBuilder b)]) = _$Accepted;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AcceptedBuilder b) => b
      ..status = AcceptedStatusEnum.valueOf('accepted');

  @BuiltValueSerializer(custom: true)
  static Serializer<Accepted> get serializer => _$AcceptedSerializer();
}

class _$AcceptedSerializer implements PrimitiveSerializer<Accepted> {
  @override
  final Iterable<Type> types = const [Accepted, _$Accepted];

  @override
  final String wireName = r'Accepted';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Accepted object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(AcceptedStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Accepted object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AcceptedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AcceptedStatusEnum),
          ) as AcceptedStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Accepted deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AcceptedBuilder();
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

class AcceptedStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'accepted')
  static const AcceptedStatusEnum accepted = _$acceptedStatusEnum_accepted;

  static Serializer<AcceptedStatusEnum> get serializer => _$acceptedStatusEnumSerializer;

  const AcceptedStatusEnum._(String name): super(name);

  static BuiltSet<AcceptedStatusEnum> get values => _$acceptedStatusEnumValues;
  static AcceptedStatusEnum valueOf(String name) => _$acceptedStatusEnumValueOf(name);
}

