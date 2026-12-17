// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserSummary extends UserSummary {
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

  factory _$UserSummary([void Function(UserSummaryBuilder)? updates]) =>
      (UserSummaryBuilder()..update(updates))._build();

  _$UserSummary._(
      {required this.id,
      required this.handle,
      required this.displayName,
      this.avatarUrl,
      required this.defaultAvatar,
      required this.isVerifiedCreator,
      this.verificationKind})
      : super._();
  @override
  UserSummary rebuild(void Function(UserSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserSummaryBuilder toBuilder() => UserSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserSummary &&
        id == other.id &&
        handle == other.handle &&
        displayName == other.displayName &&
        avatarUrl == other.avatarUrl &&
        defaultAvatar == other.defaultAvatar &&
        isVerifiedCreator == other.isVerifiedCreator &&
        verificationKind == other.verificationKind;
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
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserSummary')
          ..add('id', id)
          ..add('handle', handle)
          ..add('displayName', displayName)
          ..add('avatarUrl', avatarUrl)
          ..add('defaultAvatar', defaultAvatar)
          ..add('isVerifiedCreator', isVerifiedCreator)
          ..add('verificationKind', verificationKind))
        .toString();
  }
}

class UserSummaryBuilder implements Builder<UserSummary, UserSummaryBuilder> {
  _$UserSummary? _$v;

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

  UserSummaryBuilder() {
    UserSummary._defaults(this);
  }

  UserSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _handle = $v.handle;
      _displayName = $v.displayName;
      _avatarUrl = $v.avatarUrl;
      _defaultAvatar = $v.defaultAvatar;
      _isVerifiedCreator = $v.isVerifiedCreator;
      _verificationKind = $v.verificationKind;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserSummary other) {
    _$v = other as _$UserSummary;
  }

  @override
  void update(void Function(UserSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserSummary build() => _build();

  _$UserSummary _build() {
    final _$result = _$v ??
        _$UserSummary._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'UserSummary', 'id'),
          handle: BuiltValueNullFieldError.checkNotNull(
              handle, r'UserSummary', 'handle'),
          displayName: BuiltValueNullFieldError.checkNotNull(
              displayName, r'UserSummary', 'displayName'),
          avatarUrl: avatarUrl,
          defaultAvatar: BuiltValueNullFieldError.checkNotNull(
              defaultAvatar, r'UserSummary', 'defaultAvatar'),
          isVerifiedCreator: BuiltValueNullFieldError.checkNotNull(
              isVerifiedCreator, r'UserSummary', 'isVerifiedCreator'),
          verificationKind: verificationKind,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
