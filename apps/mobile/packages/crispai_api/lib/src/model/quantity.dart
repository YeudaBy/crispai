//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'quantity.g.dart';

/// Quantity
///
/// Properties:
/// * [min] 
/// * [max] 
@BuiltValue()
abstract class Quantity implements Built<Quantity, QuantityBuilder> {
  @BuiltValueField(wireName: r'min')
  String get min;

  @BuiltValueField(wireName: r'max')
  String? get max;

  Quantity._();

  factory Quantity([void updates(QuantityBuilder b)]) = _$Quantity;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(QuantityBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Quantity> get serializer => _$QuantitySerializer();
}

class _$QuantitySerializer implements PrimitiveSerializer<Quantity> {
  @override
  final Iterable<Type> types = const [Quantity, _$Quantity];

  @override
  final String wireName = r'Quantity';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Quantity object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'min';
    yield serializers.serialize(
      object.min,
      specifiedType: const FullType(String),
    );
    yield r'max';
    yield object.max == null ? null : serializers.serialize(
      object.max,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Quantity object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required QuantityBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'min':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.min = valueDes;
          break;
        case r'max':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.max = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Quantity deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = QuantityBuilder();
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

