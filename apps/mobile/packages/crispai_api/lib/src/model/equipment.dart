//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'equipment.g.dart';

/// Equipment
///
/// Properties:
/// * [name] 
/// * [equipmentId] 
@BuiltValue()
abstract class Equipment implements Built<Equipment, EquipmentBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'equipment_id')
  String? get equipmentId;

  Equipment._();

  factory Equipment([void updates(EquipmentBuilder b)]) = _$Equipment;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EquipmentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Equipment> get serializer => _$EquipmentSerializer();
}

class _$EquipmentSerializer implements PrimitiveSerializer<Equipment> {
  @override
  final Iterable<Type> types = const [Equipment, _$Equipment];

  @override
  final String wireName = r'Equipment';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Equipment object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'equipment_id';
    yield object.equipmentId == null ? null : serializers.serialize(
      object.equipmentId,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Equipment object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EquipmentBuilder result,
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
  Equipment deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EquipmentBuilder();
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

