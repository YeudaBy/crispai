//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'approve_verification_in.g.dart';

/// ApproveVerificationIn
///
/// Properties:
/// * [kind] 
/// * [note] 
@BuiltValue()
abstract class ApproveVerificationIn implements Built<ApproveVerificationIn, ApproveVerificationInBuilder> {
  @BuiltValueField(wireName: r'kind')
  VerificationKind? get kind;
  // enum kindEnum {  chef,  creator,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  ApproveVerificationIn._();

  factory ApproveVerificationIn([void updates(ApproveVerificationInBuilder b)]) = _$ApproveVerificationIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ApproveVerificationInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ApproveVerificationIn> get serializer => _$ApproveVerificationInSerializer();
}

class _$ApproveVerificationInSerializer implements PrimitiveSerializer<ApproveVerificationIn> {
  @override
  final Iterable<Type> types = const [ApproveVerificationIn, _$ApproveVerificationIn];

  @override
  final String wireName = r'ApproveVerificationIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ApproveVerificationIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType.nullable(VerificationKind),
      );
    }
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ApproveVerificationIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ApproveVerificationInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(VerificationKind),
          ) as VerificationKind?;
          if (valueDes == null) continue;
          result.kind = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  ApproveVerificationIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ApproveVerificationInBuilder();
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

