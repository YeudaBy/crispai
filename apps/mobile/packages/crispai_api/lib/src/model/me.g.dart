// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MeSignInMethodsEnum _$meSignInMethodsEnum_password =
    const MeSignInMethodsEnum._('password');
const MeSignInMethodsEnum _$meSignInMethodsEnum_google =
    const MeSignInMethodsEnum._('google');
const MeSignInMethodsEnum _$meSignInMethodsEnum_apple =
    const MeSignInMethodsEnum._('apple');

MeSignInMethodsEnum _$meSignInMethodsEnumValueOf(String name) {
  switch (name) {
    case 'password':
      return _$meSignInMethodsEnum_password;
    case 'google':
      return _$meSignInMethodsEnum_google;
    case 'apple':
      return _$meSignInMethodsEnum_apple;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeSignInMethodsEnum> _$meSignInMethodsEnumValues =
    BuiltSet<MeSignInMethodsEnum>(const <MeSignInMethodsEnum>[
  _$meSignInMethodsEnum_password,
  _$meSignInMethodsEnum_google,
  _$meSignInMethodsEnum_apple,
]);

Serializer<MeSignInMethodsEnum> _$meSignInMethodsEnumSerializer =
    _$MeSignInMethodsEnumSerializer();

class _$MeSignInMethodsEnumSerializer
    implements PrimitiveSerializer<MeSignInMethodsEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'password': 'password',
    'google': 'google',
    'apple': 'apple',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'password': 'password',
    'google': 'google',
    'apple': 'apple',
  };

  @override
  final Iterable<Type> types = const <Type>[MeSignInMethodsEnum];
  @override
  final String wireName = 'MeSignInMethodsEnum';

  @override
  Object serialize(Serializers serializers, MeSignInMethodsEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeSignInMethodsEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeSignInMethodsEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Me extends Me {
  @override
  final String id;
  @override
  final String handle;
  @override
  final String displayName;
  @override
  final String? avatarUrl;
  @override
  final DefaultAvatar defaultAvatar;
  @override
  final bool isVerifiedCreator;
  @override
  final VerificationKind? verificationKind;
  @override
  final String? bannerUrl;
  @override
  final String? bio;
  @override
  final BuiltList<ProfileLink> links;
  @override
  final int recipeCount;
  @override
  final int followerCount;
  @override
  final int followingCount;
  @override
  final ActivityVisibility activityVisibility;
  @override
  final DateTime createdAt;
  @override
  final String email;
  @override
  final bool emailVerified;
  @override
  final Role role;
  @override
  final String locale;
  @override
  final MeasurementSystem measurementSystem;
  @override
  final BuiltList<MeSignInMethodsEnum> signInMethods;

  factory _$Me([void Function(MeBuilder)? updates]) =>
      (MeBuilder()..update(updates))._build();

  _$Me._(
      {required this.id,
      required this.handle,
      required this.displayName,
      this.avatarUrl,
      required this.defaultAvatar,
      required this.isVerifiedCreator,
      this.verificationKind,
      this.bannerUrl,
      this.bio,
      required this.links,
      required this.recipeCount,
      required this.followerCount,
      required this.followingCount,
      required this.activityVisibility,
      required this.createdAt,
      required this.email,
      required this.emailVerified,
      required this.role,
      required this.locale,
      required this.measurementSystem,
      required this.signInMethods})
      : super._();
  @override
  Me rebuild(void Function(MeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeBuilder toBuilder() => MeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Me &&
        id == other.id &&
        handle == other.handle &&
        displayName == other.displayName &&
        avatarUrl == other.avatarUrl &&
        defaultAvatar == other.defaultAvatar &&
        isVerifiedCreator == other.isVerifiedCreator &&
        verificationKind == other.verificationKind &&
        bannerUrl == other.bannerUrl &&
        bio == other.bio &&
        links == other.links &&
        recipeCount == other.recipeCount &&
        followerCount == other.followerCount &&
        followingCount == other.followingCount &&
        activityVisibility == other.activityVisibility &&
        createdAt == other.createdAt &&
        email == other.email &&
        emailVerified == other.emailVerified &&
        role == other.role &&
        locale == other.locale &&
        measurementSystem == other.measurementSystem &&
        signInMethods == other.signInMethods;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, handle.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, avatarUrl.hashCode);
    _$hash = $jc(_$hash, defaultAvatar.hashCode);
    _$hash = $jc(_$hash, isVerifiedCreator.hashCode);
    _$hash = $jc(_$hash, verificationKind.hashCode);
    _$hash = $jc(_$hash, bannerUrl.hashCode);
    _$hash = $jc(_$hash, bio.hashCode);
    _$hash = $jc(_$hash, links.hashCode);
    _$hash = $jc(_$hash, recipeCount.hashCode);
    _$hash = $jc(_$hash, followerCount.hashCode);
    _$hash = $jc(_$hash, followingCount.hashCode);
    _$hash = $jc(_$hash, activityVisibility.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, emailVerified.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, measurementSystem.hashCode);
    _$hash = $jc(_$hash, signInMethods.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Me')
          ..add('id', id)
          ..add('handle', handle)
          ..add('displayName', displayName)
          ..add('avatarUrl', avatarUrl)
          ..add('defaultAvatar', defaultAvatar)
          ..add('isVerifiedCreator', isVerifiedCreator)
          ..add('verificationKind', verificationKind)
          ..add('bannerUrl', bannerUrl)
          ..add('bio', bio)
          ..add('links', links)
          ..add('recipeCount', recipeCount)
          ..add('followerCount', followerCount)
          ..add('followingCount', followingCount)
          ..add('activityVisibility', activityVisibility)
          ..add('createdAt', createdAt)
          ..add('email', email)
          ..add('emailVerified', emailVerified)
          ..add('role', role)
          ..add('locale', locale)
          ..add('measurementSystem', measurementSystem)
          ..add('signInMethods', signInMethods))
        .toString();
  }
}

class MeBuilder implements Builder<Me, MeBuilder> {
  _$Me? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _handle;
  String? get handle => _$this._handle;
  set handle(String? handle) => _$this._handle = handle;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _avatarUrl;
  String? get avatarUrl => _$this._avatarUrl;
  set avatarUrl(String? avatarUrl) => _$this._avatarUrl = avatarUrl;

  DefaultAvatar? _defaultAvatar;
  DefaultAvatar? get defaultAvatar => _$this._defaultAvatar;
  set defaultAvatar(DefaultAvatar? defaultAvatar) =>
      _$this._defaultAvatar = defaultAvatar;

  bool? _isVerifiedCreator;
  bool? get isVerifiedCreator => _$this._isVerifiedCreator;
  set isVerifiedCreator(bool? isVerifiedCreator) =>
      _$this._isVerifiedCreator = isVerifiedCreator;

  VerificationKind? _verificationKind;
  VerificationKind? get verificationKind => _$this._verificationKind;
  set verificationKind(VerificationKind? verificationKind) =>
      _$this._verificationKind = verificationKind;

  String? _bannerUrl;
  String? get bannerUrl => _$this._bannerUrl;
  set bannerUrl(String? bannerUrl) => _$this._bannerUrl = bannerUrl;

  String? _bio;
  String? get bio => _$this._bio;
  set bio(String? bio) => _$this._bio = bio;

  ListBuilder<ProfileLink>? _links;
  ListBuilder<ProfileLink> get links =>
      _$this._links ??= ListBuilder<ProfileLink>();
  set links(ListBuilder<ProfileLink>? links) => _$this._links = links;

  int? _recipeCount;
  int? get recipeCount => _$this._recipeCount;
  set recipeCount(int? recipeCount) => _$this._recipeCount = recipeCount;

  int? _followerCount;
  int? get followerCount => _$this._followerCount;
  set followerCount(int? followerCount) =>
      _$this._followerCount = followerCount;

  int? _followingCount;
  int? get followingCount => _$this._followingCount;
  set followingCount(int? followingCount) =>
      _$this._followingCount = followingCount;

  ActivityVisibility? _activityVisibility;
  ActivityVisibility? get activityVisibility => _$this._activityVisibility;
  set activityVisibility(ActivityVisibility? activityVisibility) =>
      _$this._activityVisibility = activityVisibility;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  bool? _emailVerified;
  bool? get emailVerified => _$this._emailVerified;
  set emailVerified(bool? emailVerified) =>
      _$this._emailVerified = emailVerified;

  Role? _role;
  Role? get role => _$this._role;
  set role(Role? role) => _$this._role = role;

  String? _locale;
  String? get locale => _$this._locale;
  set locale(String? locale) => _$this._locale = locale;

  MeasurementSystem? _measurementSystem;
  MeasurementSystem? get measurementSystem => _$this._measurementSystem;
  set measurementSystem(MeasurementSystem? measurementSystem) =>
      _$this._measurementSystem = measurementSystem;

  ListBuilder<MeSignInMethodsEnum>? _signInMethods;
  ListBuilder<MeSignInMethodsEnum> get signInMethods =>
      _$this._signInMethods ??= ListBuilder<MeSignInMethodsEnum>();
  set signInMethods(ListBuilder<MeSignInMethodsEnum>? signInMethods) =>
      _$this._signInMethods = signInMethods;

  MeBuilder() {
    Me._defaults(this);
  }

  MeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _handle = $v.handle;
      _displayName = $v.displayName;
      _avatarUrl = $v.avatarUrl;
      _defaultAvatar = $v.defaultAvatar;
      _isVerifiedCreator = $v.isVerifiedCreator;
      _verificationKind = $v.verificationKind;
      _bannerUrl = $v.bannerUrl;
      _bio = $v.bio;
      _links = $v.links.toBuilder();
      _recipeCount = $v.recipeCount;
      _followerCount = $v.followerCount;
      _followingCount = $v.followingCount;
      _activityVisibility = $v.activityVisibility;
      _createdAt = $v.createdAt;
      _email = $v.email;
      _emailVerified = $v.emailVerified;
      _role = $v.role;
      _locale = $v.locale;
      _measurementSystem = $v.measurementSystem;
      _signInMethods = $v.signInMethods.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Me other) {
    _$v = other as _$Me;
  }

  @override
  void update(void Function(MeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Me build() => _build();

  _$Me _build() {
    _$Me _$result;
    try {
      _$result = _$v ??
          _$Me._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Me', 'id'),
            handle:
                BuiltValueNullFieldError.checkNotNull(handle, r'Me', 'handle'),
            displayName: BuiltValueNullFieldError.checkNotNull(
                displayName, r'Me', 'displayName'),
            avatarUrl: avatarUrl,
            defaultAvatar: BuiltValueNullFieldError.checkNotNull(
                defaultAvatar, r'Me', 'defaultAvatar'),
            isVerifiedCreator: BuiltValueNullFieldError.checkNotNull(
                isVerifiedCreator, r'Me', 'isVerifiedCreator'),
            verificationKind: verificationKind,
            bannerUrl: bannerUrl,
            bio: bio,
            links: links.build(),
            recipeCount: BuiltValueNullFieldError.checkNotNull(
                recipeCount, r'Me', 'recipeCount'),
            followerCount: BuiltValueNullFieldError.checkNotNull(
                followerCount, r'Me', 'followerCount'),
            followingCount: BuiltValueNullFieldError.checkNotNull(
                followingCount, r'Me', 'followingCount'),
            activityVisibility: BuiltValueNullFieldError.checkNotNull(
                activityVisibility, r'Me', 'activityVisibility'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Me', 'createdAt'),
            email: BuiltValueNullFieldError.checkNotNull(email, r'Me', 'email'),
            emailVerified: BuiltValueNullFieldError.checkNotNull(
                emailVerified, r'Me', 'emailVerified'),
            role: BuiltValueNullFieldError.checkNotNull(role, r'Me', 'role'),
            locale:
                BuiltValueNullFieldError.checkNotNull(locale, r'Me', 'locale'),
            measurementSystem: BuiltValueNullFieldError.checkNotNull(
                measurementSystem, r'Me', 'measurementSystem'),
            signInMethods: signInMethods.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'links';
        links.build();

        _$failedField = 'signInMethods';
        signInMethods.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Me', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
