//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mfa_code.g.dart';

/// MfaCode
///
/// Properties:
/// * [code] - The 6-digit code from the authenticator app.
@BuiltValue()
abstract class MfaCode implements Built<MfaCode, MfaCodeBuilder> {
  /// The 6-digit code from the authenticator app.
  @BuiltValueField(wireName: r'code')
  String get code;

  MfaCode._();

  factory MfaCode([void updates(MfaCodeBuilder b)]) = _$MfaCode;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MfaCodeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MfaCode> get serializer => _$MfaCodeSerializer();
}

class _$MfaCodeSerializer implements PrimitiveSerializer<MfaCode> {
  @override
  final Iterable<Type> types = const [MfaCode, _$MfaCode];

  @override
  final String wireName = r'MfaCode';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MfaCode object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MfaCode object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MfaCodeBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MfaCode deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MfaCodeBuilder();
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

