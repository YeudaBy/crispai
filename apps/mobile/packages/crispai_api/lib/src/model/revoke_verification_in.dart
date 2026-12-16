//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'revoke_verification_in.g.dart';

/// RevokeVerificationIn
///
/// Properties:
/// * [note] - Why. The user sees it.
@BuiltValue()
abstract class RevokeVerificationIn implements Built<RevokeVerificationIn, RevokeVerificationInBuilder> {
  /// Why. The user sees it.
  @BuiltValueField(wireName: r'note')
  String get note;

  RevokeVerificationIn._();

  factory RevokeVerificationIn([void updates(RevokeVerificationInBuilder b)]) = _$RevokeVerificationIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RevokeVerificationInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RevokeVerificationIn> get serializer => _$RevokeVerificationInSerializer();
}

class _$RevokeVerificationInSerializer implements PrimitiveSerializer<RevokeVerificationIn> {
  @override
  final Iterable<Type> types = const [RevokeVerificationIn, _$RevokeVerificationIn];

  @override
  final String wireName = r'RevokeVerificationIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RevokeVerificationIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'note';
    yield serializers.serialize(
      object.note,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RevokeVerificationIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RevokeVerificationInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RevokeVerificationIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RevokeVerificationInBuilder();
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

