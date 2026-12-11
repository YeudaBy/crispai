//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mfa_status.g.dart';

/// MfaStatus
///
/// Properties:
/// * [enrolled] - An authenticator app is set up for this account.
/// * [required_] - This account must use two-step sign-in for staff tools.
/// * [verified] - This session passed the second step.
@BuiltValue()
abstract class MfaStatus implements Built<MfaStatus, MfaStatusBuilder> {
  /// An authenticator app is set up for this account.
  @BuiltValueField(wireName: r'enrolled')
  bool get enrolled;

  /// This account must use two-step sign-in for staff tools.
  @BuiltValueField(wireName: r'required')
  bool get required_;

  /// This session passed the second step.
  @BuiltValueField(wireName: r'verified')
  bool get verified;

  MfaStatus._();

  factory MfaStatus([void updates(MfaStatusBuilder b)]) = _$MfaStatus;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MfaStatusBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MfaStatus> get serializer => _$MfaStatusSerializer();
}

class _$MfaStatusSerializer implements PrimitiveSerializer<MfaStatus> {
  @override
  final Iterable<Type> types = const [MfaStatus, _$MfaStatus];

  @override
  final String wireName = r'MfaStatus';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MfaStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enrolled';
    yield serializers.serialize(
      object.enrolled,
      specifiedType: const FullType(bool),
    );
    yield r'required';
    yield serializers.serialize(
      object.required_,
      specifiedType: const FullType(bool),
    );
    yield r'verified';
    yield serializers.serialize(
      object.verified,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MfaStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MfaStatusBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enrolled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enrolled = valueDes;
          break;
        case r'required':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.required_ = valueDes;
          break;
        case r'verified':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.verified = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MfaStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MfaStatusBuilder();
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

