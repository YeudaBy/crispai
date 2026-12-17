//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/activity_visibility.dart';
import 'package:crispai_api/src/model/default_avatar.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:crispai_api/src/model/profile_link.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'user_profile.g.dart';

/// UserProfile
///
/// Properties:
/// * [id] 
/// * [handle] 
/// * [displayName] 
/// * [avatarUrl] 
/// * [defaultAvatar] - The drawing to show when `avatar_url` is null: the user's pick, or one assigned from the user id. Drawings: packages/default-avatars.
/// * [isVerifiedCreator] - Kept for older clients. True when `verification_kind` is set.
/// * [verificationKind] 
/// * [bannerUrl] 
/// * [bio] 
/// * [links] 
/// * [recipeCount] 
/// * [followerCount] 
/// * [followingCount] 
/// * [activityVisibility] - Who sees what this user cooks, publishes and comments in the activity feed: `public` (everyone, with their name), `followers` (only people who follow them) or `anonymous` (everyone, as \"someone\"). Followers only until they change it. Clients use it to show the profile's activity tab, a locked card, or no tab at all.
/// * [createdAt] 
@BuiltValue()
abstract class UserProfile implements Built<UserProfile, UserProfileBuilder> {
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

  @BuiltValueField(wireName: r'banner_url')
  String? get bannerUrl;

  @BuiltValueField(wireName: r'bio')
  String? get bio;

  @BuiltValueField(wireName: r'links')
  BuiltList<ProfileLink> get links;

  @BuiltValueField(wireName: r'recipe_count')
  int get recipeCount;

  @BuiltValueField(wireName: r'follower_count')
  int get followerCount;

  @BuiltValueField(wireName: r'following_count')
  int get followingCount;

  /// Who sees what this user cooks, publishes and comments in the activity feed: `public` (everyone, with their name), `followers` (only people who follow them) or `anonymous` (everyone, as \"someone\"). Followers only until they change it. Clients use it to show the profile's activity tab, a locked card, or no tab at all.
  @BuiltValueField(wireName: r'activity_visibility')
  ActivityVisibility get activityVisibility;
  // enum activityVisibilityEnum {  public,  followers,  anonymous,  };

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  UserProfile._();

  factory UserProfile([void updates(UserProfileBuilder b)]) = _$UserProfile;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UserProfileBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UserProfile> get serializer => _$UserProfileSerializer();
}

class _$UserProfileSerializer implements PrimitiveSerializer<UserProfile> {
  @override
  final Iterable<Type> types = const [UserProfile, _$UserProfile];

  @override
  final String wireName = r'UserProfile';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UserProfile object, {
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
    if (object.bannerUrl != null) {
      yield r'banner_url';
      yield serializers.serialize(
        object.bannerUrl,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'bio';
    yield object.bio == null ? null : serializers.serialize(
      object.bio,
      specifiedType: const FullType.nullable(String),
    );
    yield r'links';
    yield serializers.serialize(
      object.links,
      specifiedType: const FullType(BuiltList, [FullType(ProfileLink)]),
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
    yield r'following_count';
    yield serializers.serialize(
      object.followingCount,
      specifiedType: const FullType(int),
    );
    yield r'activity_visibility';
    yield serializers.serialize(
      object.activityVisibility,
      specifiedType: const FullType(ActivityVisibility),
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
    UserProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UserProfileBuilder result,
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
        case r'banner_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.bannerUrl = valueDes;
          break;
        case r'bio':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.bio = valueDes;
          break;
        case r'links':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ProfileLink)]),
          ) as BuiltList<ProfileLink>;
          result.links.replace(valueDes);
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
        case r'following_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.followingCount = valueDes;
          break;
        case r'activity_visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ActivityVisibility),
          ) as ActivityVisibility;
          result.activityVisibility = valueDes;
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
  UserProfile deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UserProfileBuilder();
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

