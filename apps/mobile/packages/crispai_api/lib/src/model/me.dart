//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/activity_visibility.dart';
import 'package:crispai_api/src/model/default_avatar.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:crispai_api/src/model/profile_link.dart';
import 'package:crispai_api/src/model/measurement_system.dart';
import 'package:crispai_api/src/model/role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me.g.dart';

/// Me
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
/// * [email] 
/// * [emailVerified] 
/// * [role] 
/// * [locale] 
/// * [measurementSystem] 
/// * [signInMethods] - How this account can sign in. Without `password` there is no password to change, so clients hide that form.
@BuiltValue()
abstract class Me implements Built<Me, MeBuilder> {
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

  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'email_verified')
  bool get emailVerified;

  @BuiltValueField(wireName: r'role')
  Role get role;
  // enum roleEnum {  member,  moderator,  admin,  super_admin,  };

  @BuiltValueField(wireName: r'locale')
  String get locale;

  @BuiltValueField(wireName: r'measurement_system')
  MeasurementSystem get measurementSystem;
  // enum measurementSystemEnum {  metric,  imperial,  };

  /// How this account can sign in. Without `password` there is no password to change, so clients hide that form.
  @BuiltValueField(wireName: r'sign_in_methods')
  BuiltList<MeSignInMethodsEnum> get signInMethods;
  // enum signInMethodsEnum {  password,  google,  apple,  };

  Me._();

  factory Me([void updates(MeBuilder b)]) = _$Me;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Me> get serializer => _$MeSerializer();
}

class _$MeSerializer implements PrimitiveSerializer<Me> {
  @override
  final Iterable<Type> types = const [Me, _$Me];

  @override
  final String wireName = r'Me';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Me object, {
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
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'email_verified';
    yield serializers.serialize(
      object.emailVerified,
      specifiedType: const FullType(bool),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(Role),
    );
    yield r'locale';
    yield serializers.serialize(
      object.locale,
      specifiedType: const FullType(String),
    );
    yield r'measurement_system';
    yield serializers.serialize(
      object.measurementSystem,
      specifiedType: const FullType(MeasurementSystem),
    );
    yield r'sign_in_methods';
    yield serializers.serialize(
      object.signInMethods,
      specifiedType: const FullType(BuiltList, [FullType(MeSignInMethodsEnum)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Me object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeBuilder result,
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
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'email_verified':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.emailVerified = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Role),
          ) as Role;
          result.role = valueDes;
          break;
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.locale = valueDes;
          break;
        case r'measurement_system':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MeasurementSystem),
          ) as MeasurementSystem;
          result.measurementSystem = valueDes;
          break;
        case r'sign_in_methods':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(MeSignInMethodsEnum)]),
          ) as BuiltList<MeSignInMethodsEnum>;
          result.signInMethods.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Me deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeBuilder();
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

class MeSignInMethodsEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'password')
  static const MeSignInMethodsEnum password = _$meSignInMethodsEnum_password;
  @BuiltValueEnumConst(wireName: r'google')
  static const MeSignInMethodsEnum google = _$meSignInMethodsEnum_google;
  @BuiltValueEnumConst(wireName: r'apple')
  static const MeSignInMethodsEnum apple = _$meSignInMethodsEnum_apple;

  static Serializer<MeSignInMethodsEnum> get serializer => _$meSignInMethodsEnumSerializer;

  const MeSignInMethodsEnum._(String name): super(name);

  static BuiltSet<MeSignInMethodsEnum> get values => _$meSignInMethodsEnumValues;
  static MeSignInMethodsEnum valueOf(String name) => _$meSignInMethodsEnumValueOf(name);
}

