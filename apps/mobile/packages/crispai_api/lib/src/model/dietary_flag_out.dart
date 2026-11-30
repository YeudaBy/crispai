//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dietary_flag_out.g.dart';

/// DietaryFlagOut
///
/// Properties:
/// * [code] 
/// * [name] 
@BuiltValue()
abstract class DietaryFlagOut implements Built<DietaryFlagOut, DietaryFlagOutBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name')
  String get name;

  DietaryFlagOut._();

  factory DietaryFlagOut([void updates(DietaryFlagOutBuilder b)]) = _$DietaryFlagOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DietaryFlagOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DietaryFlagOut> get serializer => _$DietaryFlagOutSerializer();
}

class _$DietaryFlagOutSerializer implements PrimitiveSerializer<DietaryFlagOut> {
  @override
  final Iterable<Type> types = const [DietaryFlagOut, _$DietaryFlagOut];

  @override
  final String wireName = r'DietaryFlagOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DietaryFlagOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DietaryFlagOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DietaryFlagOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DietaryFlagOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DietaryFlagOutBuilder();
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

