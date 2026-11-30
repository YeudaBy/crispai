//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'unit_ref.g.dart';

/// UnitRef
///
/// Properties:
/// * [code] 
/// * [name] - Localized display name (singular or plural by quantity).
@BuiltValue()
abstract class UnitRef implements Built<UnitRef, UnitRefBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  /// Localized display name (singular or plural by quantity).
  @BuiltValueField(wireName: r'name')
  String get name;

  UnitRef._();

  factory UnitRef([void updates(UnitRefBuilder b)]) = _$UnitRef;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UnitRefBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UnitRef> get serializer => _$UnitRefSerializer();
}

class _$UnitRefSerializer implements PrimitiveSerializer<UnitRef> {
  @override
  final Iterable<Type> types = const [UnitRef, _$UnitRef];

  @override
  final String wireName = r'UnitRef';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UnitRef object, {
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
    UnitRef object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UnitRefBuilder result,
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
  UnitRef deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UnitRefBuilder();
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

