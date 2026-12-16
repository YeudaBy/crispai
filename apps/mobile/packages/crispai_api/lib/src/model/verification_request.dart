//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:crispai_api/src/model/verification_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'verification_request.g.dart';

/// VerificationRequest
///
/// Properties:
/// * [id] 
/// * [kind] 
/// * [status] 
/// * [links] 
/// * [statement] 
/// * [proofCode] - Put this in the bio of one of the linked social accounts until staff decide. It proves the account is yours.
/// * [reviewNote] 
/// * [decidedAt] 
/// * [createdAt] 
@BuiltValue()
abstract class VerificationRequest implements Built<VerificationRequest, VerificationRequestBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  VerificationKind get kind;
  // enum kindEnum {  chef,  creator,  };

  @BuiltValueField(wireName: r'status')
  VerificationStatus get status;
  // enum statusEnum {  pending,  approved,  rejected,  withdrawn,  revoked,  };

  @BuiltValueField(wireName: r'links')
  BuiltList<String> get links;

  @BuiltValueField(wireName: r'statement')
  String? get statement;

  /// Put this in the bio of one of the linked social accounts until staff decide. It proves the account is yours.
  @BuiltValueField(wireName: r'proof_code')
  String get proofCode;

  @BuiltValueField(wireName: r'review_note')
  String? get reviewNote;

  @BuiltValueField(wireName: r'decided_at')
  DateTime? get decidedAt;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  VerificationRequest._();

  factory VerificationRequest([void updates(VerificationRequestBuilder b)]) = _$VerificationRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VerificationRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VerificationRequest> get serializer => _$VerificationRequestSerializer();
}

class _$VerificationRequestSerializer implements PrimitiveSerializer<VerificationRequest> {
  @override
  final Iterable<Type> types = const [VerificationRequest, _$VerificationRequest];

  @override
  final String wireName = r'VerificationRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VerificationRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(VerificationKind),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(VerificationStatus),
    );
    yield r'links';
    yield serializers.serialize(
      object.links,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'statement';
    yield object.statement == null ? null : serializers.serialize(
      object.statement,
      specifiedType: const FullType.nullable(String),
    );
    yield r'proof_code';
    yield serializers.serialize(
      object.proofCode,
      specifiedType: const FullType(String),
    );
    yield r'review_note';
    yield object.reviewNote == null ? null : serializers.serialize(
      object.reviewNote,
      specifiedType: const FullType.nullable(String),
    );
    yield r'decided_at';
    yield object.decidedAt == null ? null : serializers.serialize(
      object.decidedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    VerificationRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VerificationRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VerificationKind),
          ) as VerificationKind;
          result.kind = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VerificationStatus),
          ) as VerificationStatus;
          result.status = valueDes;
          break;
        case r'links':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.links.replace(valueDes);
          break;
        case r'statement':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.statement = valueDes;
          break;
        case r'proof_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.proofCode = valueDes;
          break;
        case r'review_note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reviewNote = valueDes;
          break;
        case r'decided_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.decidedAt = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  VerificationRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VerificationRequestBuilder();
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

