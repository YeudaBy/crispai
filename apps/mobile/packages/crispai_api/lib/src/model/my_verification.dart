//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/verification_request.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/eligibility_item.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'my_verification.g.dart';

/// MyVerification
///
/// Properties:
/// * [kind] 
/// * [eligible] - True when every check is met, so you can ask.
/// * [checks] 
/// * [request] 
@BuiltValue()
abstract class MyVerification implements Built<MyVerification, MyVerificationBuilder> {
  @BuiltValueField(wireName: r'kind')
  VerificationKind? get kind;
  // enum kindEnum {  chef,  creator,  };

  /// True when every check is met, so you can ask.
  @BuiltValueField(wireName: r'eligible')
  bool get eligible;

  @BuiltValueField(wireName: r'checks')
  BuiltList<EligibilityItem> get checks;

  @BuiltValueField(wireName: r'request')
  VerificationRequest? get request;

  MyVerification._();

  factory MyVerification([void updates(MyVerificationBuilder b)]) = _$MyVerification;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MyVerificationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MyVerification> get serializer => _$MyVerificationSerializer();
}

class _$MyVerificationSerializer implements PrimitiveSerializer<MyVerification> {
  @override
  final Iterable<Type> types = const [MyVerification, _$MyVerification];

  @override
  final String wireName = r'MyVerification';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MyVerification object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield object.kind == null ? null : serializers.serialize(
      object.kind,
      specifiedType: const FullType.nullable(VerificationKind),
    );
    yield r'eligible';
    yield serializers.serialize(
      object.eligible,
      specifiedType: const FullType(bool),
    );
    yield r'checks';
    yield serializers.serialize(
      object.checks,
      specifiedType: const FullType(BuiltList, [FullType(EligibilityItem)]),
    );
    yield r'request';
    yield object.request == null ? null : serializers.serialize(
      object.request,
      specifiedType: const FullType.nullable(VerificationRequest),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MyVerification object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MyVerificationBuilder result,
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
        case r'eligible':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.eligible = valueDes;
          break;
        case r'checks':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EligibilityItem)]),
          ) as BuiltList<EligibilityItem>;
          result.checks.replace(valueDes);
          break;
        case r'request':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(VerificationRequest),
          ) as VerificationRequest?;
          if (valueDes == null) continue;
          result.request.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MyVerification deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MyVerificationBuilder();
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

