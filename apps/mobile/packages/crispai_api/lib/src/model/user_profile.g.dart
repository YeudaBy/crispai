// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserProfile extends UserProfile {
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

  factory _$UserProfile([void Function(UserProfileBuilder)? updates]) =>
      (UserProfileBuilder()..update(updates))._build();

  _$UserProfile._(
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
      required this.createdAt})
      : super._();
  @override
  UserProfile rebuild(void Function(UserProfileBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserProfileBuilder toBuilder() => UserProfileBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserProfile &&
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
        createdAt == other.createdAt;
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
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserProfile')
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
          ..add('createdAt', createdAt))
        .toString();
  }
}

class UserProfileBuilder implements Builder<UserProfile, UserProfileBuilder> {
  _$UserProfile? _$v;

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

  UserProfileBuilder() {
    UserProfile._defaults(this);
  }

  UserProfileBuilder get _$this {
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
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserProfile other) {
    _$v = other as _$UserProfile;
  }

  @override
  void update(void Function(UserProfileBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserProfile build() => _build();

  _$UserProfile _build() {
    _$UserProfile _$result;
    try {
      _$result = _$v ??
          _$UserProfile._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'UserProfile', 'id'),
            handle: BuiltValueNullFieldError.checkNotNull(
                handle, r'UserProfile', 'handle'),
            displayName: BuiltValueNullFieldError.checkNotNull(
                displayName, r'UserProfile', 'displayName'),
            avatarUrl: avatarUrl,
            defaultAvatar: BuiltValueNullFieldError.checkNotNull(
                defaultAvatar, r'UserProfile', 'defaultAvatar'),
            isVerifiedCreator: BuiltValueNullFieldError.checkNotNull(
                isVerifiedCreator, r'UserProfile', 'isVerifiedCreator'),
            verificationKind: verificationKind,
            bannerUrl: bannerUrl,
            bio: bio,
            links: links.build(),
            recipeCount: BuiltValueNullFieldError.checkNotNull(
                recipeCount, r'UserProfile', 'recipeCount'),
            followerCount: BuiltValueNullFieldError.checkNotNull(
                followerCount, r'UserProfile', 'followerCount'),
            followingCount: BuiltValueNullFieldError.checkNotNull(
                followingCount, r'UserProfile', 'followingCount'),
            activityVisibility: BuiltValueNullFieldError.checkNotNull(
                activityVisibility, r'UserProfile', 'activityVisibility'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'UserProfile', 'createdAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'links';
        links.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UserProfile', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
