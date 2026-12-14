//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/push_device_out.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_device_list.g.dart';

/// PushDeviceList
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class PushDeviceList implements Built<PushDeviceList, PushDeviceListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<PushDeviceOut> get items;

  PushDeviceList._();

  factory PushDeviceList([void updates(PushDeviceListBuilder b)]) = _$PushDeviceList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushDeviceListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushDeviceList> get serializer => _$PushDeviceListSerializer();
}

class _$PushDeviceListSerializer implements PrimitiveSerializer<PushDeviceList> {
  @override
  final Iterable<Type> types = const [PushDeviceList, _$PushDeviceList];

  @override
  final String wireName = r'PushDeviceList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushDeviceList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(PushDeviceOut)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PushDeviceList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushDeviceListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PushDeviceOut)]),
          ) as BuiltList<PushDeviceOut>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushDeviceList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushDeviceListBuilder();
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

