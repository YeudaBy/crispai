//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/amount.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'servings_in.g.dart';

/// ServingsIn
///
/// Properties:
/// * [amount] 
/// * [unit] 
@BuiltValue()
abstract class ServingsIn implements Built<ServingsIn, ServingsInBuilder> {
  @BuiltValueField(wireName: r'amount')
  Amount? get amount;

  @BuiltValueField(wireName: r'unit')
  String? get unit;

  ServingsIn._();

  factory ServingsIn([void updates(ServingsInBuilder b)]) = _$ServingsIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ServingsInBuilder b) => b
      ..unit = 'servings';

  @BuiltValueSerializer(custom: true)
  static Serializer<ServingsIn> get serializer => _$ServingsInSerializer();
}

class _$ServingsInSerializer implements PrimitiveSerializer<ServingsIn> {
  @override
  final Iterable<Type> types = const [ServingsIn, _$ServingsIn];

  @override
  final String wireName = r'ServingsIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ServingsIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.amount != null) {
      yield r'amount';
      yield serializers.serialize(
        object.amount,
        specifiedType: const FullType(Amount),
      );
    }
    if (object.unit != null) {
      yield r'unit';
      yield serializers.serialize(
        object.unit,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ServingsIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ServingsInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Amount),
          ) as Amount;
          result.amount.replace(valueDes);
          break;
        case r'unit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.unit = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ServingsIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ServingsInBuilder();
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

