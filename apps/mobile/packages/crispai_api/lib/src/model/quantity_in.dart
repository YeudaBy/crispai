//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/max.dart';
import 'package:crispai_api/src/model/min.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'quantity_in.g.dart';

/// QuantityIn
///
/// Properties:
/// * [min] 
/// * [max] 
@BuiltValue()
abstract class QuantityIn implements Built<QuantityIn, QuantityInBuilder> {
  @BuiltValueField(wireName: r'min')
  Min get min;

  @BuiltValueField(wireName: r'max')
  Max? get max;

  QuantityIn._();

  factory QuantityIn([void updates(QuantityInBuilder b)]) = _$QuantityIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(QuantityInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<QuantityIn> get serializer => _$QuantityInSerializer();
}

class _$QuantityInSerializer implements PrimitiveSerializer<QuantityIn> {
  @override
  final Iterable<Type> types = const [QuantityIn, _$QuantityIn];

  @override
  final String wireName = r'QuantityIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    QuantityIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'min';
    yield serializers.serialize(
      object.min,
      specifiedType: const FullType(Min),
    );
    if (object.max != null) {
      yield r'max';
      yield serializers.serialize(
        object.max,
        specifiedType: const FullType.nullable(Max),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    QuantityIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required QuantityInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'min':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Min),
          ) as Min;
          result.min.replace(valueDes);
          break;
        case r'max':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Max),
          ) as Max?;
          if (valueDes == null) continue;
          result.max.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  QuantityIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = QuantityInBuilder();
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

