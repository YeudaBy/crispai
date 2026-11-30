//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'equipment_in.g.dart';

/// EquipmentIn
///
/// Properties:
/// * [name] 
/// * [equipmentId] 
@BuiltValue()
abstract class EquipmentIn implements Built<EquipmentIn, EquipmentInBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'equipment_id')
  String? get equipmentId;

  EquipmentIn._();

  factory EquipmentIn([void updates(EquipmentInBuilder b)]) = _$EquipmentIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EquipmentInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EquipmentIn> get serializer => _$EquipmentInSerializer();
}

class _$EquipmentInSerializer implements PrimitiveSerializer<EquipmentIn> {
  @override
  final Iterable<Type> types = const [EquipmentIn, _$EquipmentIn];

  @override
  final String wireName = r'EquipmentIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EquipmentIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.equipmentId != null) {
      yield r'equipment_id';
      yield serializers.serialize(
        object.equipmentId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EquipmentIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EquipmentInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'equipment_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.equipmentId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EquipmentIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EquipmentInBuilder();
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

