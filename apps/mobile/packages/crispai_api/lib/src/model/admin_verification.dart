//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:crispai_api/src/model/verification_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_verification.g.dart';

/// AdminVerification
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
/// * [user] 
/// * [reviewer] 
/// * [accountCreatedAt] 
/// * [recipeCount] 
/// * [followerCount] 
/// * [mfaEnabled] 
@BuiltValue()
abstract class AdminVerification implements Built<AdminVerification, AdminVerificationBuilder> {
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

  @BuiltValueField(wireName: r'user')
  UserSummary get user;

  @BuiltValueField(wireName: r'reviewer')
  UserSummary? get reviewer;

  @BuiltValueField(wireName: r'account_created_at')
  DateTime get accountCreatedAt;

  @BuiltValueField(wireName: r'recipe_count')
  int get recipeCount;

  @BuiltValueField(wireName: r'follower_count')
  int get followerCount;

  @BuiltValueField(wireName: r'mfa_enabled')
  bool get mfaEnabled;

  AdminVerification._();

  factory AdminVerification([void updates(AdminVerificationBuilder b)]) = _$AdminVerification;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminVerificationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminVerification> get serializer => _$AdminVerificationSerializer();
}

class _$AdminVerificationSerializer implements PrimitiveSerializer<AdminVerification> {
  @override
  final Iterable<Type> types = const [AdminVerification, _$AdminVerification];

  @override
  final String wireName = r'AdminVerification';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminVerification object, {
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
    yield r'user';
    yield serializers.serialize(
      object.user,
      specifiedType: const FullType(UserSummary),
    );
    yield r'reviewer';
    yield object.reviewer == null ? null : serializers.serialize(
      object.reviewer,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'account_created_at';
    yield serializers.serialize(
      object.accountCreatedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'recipe_count';
    yield serializers.serialize(
      object.recipeCount,
      specifiedType: const FullType(int),
    );
    yield r'follower_count';
    yield serializers.serialize(
      object.followerCount,
      specifiedType: const FullType(int),
    );
    yield r'mfa_enabled';
    yield serializers.serialize(
      object.mfaEnabled,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminVerification object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminVerificationBuilder result,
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
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UserSummary),
          ) as UserSummary;
          result.user.replace(valueDes);
          break;
        case r'reviewer':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.reviewer.replace(valueDes);
          break;
        case r'account_created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.accountCreatedAt = valueDes;
          break;
        case r'recipe_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.recipeCount = valueDes;
          break;
        case r'follower_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.followerCount = valueDes;
          break;
        case r'mfa_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.mfaEnabled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminVerification deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminVerificationBuilder();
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

