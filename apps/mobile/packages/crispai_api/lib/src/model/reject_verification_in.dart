//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reject_verification_in.g.dart';

/// RejectVerificationIn
///
/// Properties:
/// * [note] - Why. The user sees it.
@BuiltValue()
abstract class RejectVerificationIn implements Built<RejectVerificationIn, RejectVerificationInBuilder> {
  /// Why. The user sees it.
  @BuiltValueField(wireName: r'note')
  String get note;

  RejectVerificationIn._();

  factory RejectVerificationIn([void updates(RejectVerificationInBuilder b)]) = _$RejectVerificationIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RejectVerificationInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RejectVerificationIn> get serializer => _$RejectVerificationInSerializer();
}

class _$RejectVerificationInSerializer implements PrimitiveSerializer<RejectVerificationIn> {
  @override
  final Iterable<Type> types = const [RejectVerificationIn, _$RejectVerificationIn];

  @override
  final String wireName = r'RejectVerificationIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RejectVerificationIn object, {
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
    RejectVerificationIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RejectVerificationInBuilder result,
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
  RejectVerificationIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RejectVerificationInBuilder();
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

