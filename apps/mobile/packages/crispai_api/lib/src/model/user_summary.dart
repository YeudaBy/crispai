//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/default_avatar.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'user_summary.g.dart';

/// Compact public representation (authors, commenters).
///
/// Properties:
/// * [id] 
/// * [handle] 
/// * [displayName] 
/// * [avatarUrl] 
/// * [defaultAvatar] - The drawing to show when `avatar_url` is null: the user's pick, or one assigned from the user id. Drawings: packages/default-avatars.
/// * [isVerifiedCreator] - Kept for older clients. True when `verification_kind` is set.
/// * [verificationKind] 
@BuiltValue()
abstract class UserSummary implements Built<UserSummary, UserSummaryBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'handle')
  String get handle;

  @BuiltValueField(wireName: r'display_name')
  String get displayName;

  @BuiltValueField(wireName: r'avatar_url')
  String? get avatarUrl;

  /// The drawing to show when `avatar_url` is null: the user's pick, or one assigned from the user id. Drawings: packages/default-avatars.
  @BuiltValueField(wireName: r'default_avatar')
  DefaultAvatar get defaultAvatar;
  // enum defaultAvatarEnum {  pot,  whisk,  rolling_pin,  bread,  cookie,  egg,  mug,  spoon,  cupcake,  pan,  };

  /// Kept for older clients. True when `verification_kind` is set.
  @BuiltValueField(wireName: r'is_verified_creator')
  bool get isVerifiedCreator;

  @BuiltValueField(wireName: r'verification_kind')
  VerificationKind? get verificationKind;
  // enum verificationKindEnum {  chef,  creator,  };

  UserSummary._();

  factory UserSummary([void updates(UserSummaryBuilder b)]) = _$UserSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UserSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UserSummary> get serializer => _$UserSummarySerializer();
}

class _$UserSummarySerializer implements PrimitiveSerializer<UserSummary> {
  @override
  final Iterable<Type> types = const [UserSummary, _$UserSummary];

  @override
  final String wireName = r'UserSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UserSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'handle';
    yield serializers.serialize(
      object.handle,
      specifiedType: const FullType(String),
    );
    yield r'display_name';
    yield serializers.serialize(
      object.displayName,
      specifiedType: const FullType(String),
    );
    if (object.avatarUrl != null) {
      yield r'avatar_url';
      yield serializers.serialize(
        object.avatarUrl,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'default_avatar';
    yield serializers.serialize(
      object.defaultAvatar,
      specifiedType: const FullType(DefaultAvatar),
    );
    yield r'is_verified_creator';
    yield serializers.serialize(
      object.isVerifiedCreator,
      specifiedType: const FullType(bool),
    );
    if (object.verificationKind != null) {
      yield r'verification_kind';
      yield serializers.serialize(
        object.verificationKind,
        specifiedType: const FullType.nullable(VerificationKind),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UserSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UserSummaryBuilder result,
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
        case r'handle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.handle = valueDes;
          break;
        case r'display_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.displayName = valueDes;
          break;
        case r'avatar_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.avatarUrl = valueDes;
          break;
        case r'default_avatar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DefaultAvatar),
          ) as DefaultAvatar;
          result.defaultAvatar = valueDes;
          break;
        case r'is_verified_creator':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isVerifiedCreator = valueDes;
          break;
        case r'verification_kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(VerificationKind),
          ) as VerificationKind?;
          if (valueDes == null) continue;
          result.verificationKind = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UserSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UserSummaryBuilder();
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

