// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MeUpdate extends MeUpdate {
  @override
  final String? handle;
  @override
  final String? displayName;
  @override
  final String? bio;
  @override
  final BuiltList<ProfileLink>? links;
  @override
  final String? locale;
  @override
  final MeasurementSystem? measurementSystem;
  @override
  final ActivityVisibility? activityVisibility;
  @override
  final String? avatarMediaId;
  @override
  final DefaultAvatar? defaultAvatar;
  @override
  final String? bannerMediaId;

  factory _$MeUpdate([void Function(MeUpdateBuilder)? updates]) =>
      (MeUpdateBuilder()..update(updates))._build();

  _$MeUpdate._(
      {this.handle,
      this.displayName,
      this.bio,
      this.links,
      this.locale,
      this.measurementSystem,
      this.activityVisibility,
      this.avatarMediaId,
      this.defaultAvatar,
      this.bannerMediaId})
      : super._();
  @override
  MeUpdate rebuild(void Function(MeUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeUpdateBuilder toBuilder() => MeUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MeUpdate &&
        handle == other.handle &&
        displayName == other.displayName &&
        bio == other.bio &&
        links == other.links &&
        locale == other.locale &&
        measurementSystem == other.measurementSystem &&
        activityVisibility == other.activityVisibility &&
        avatarMediaId == other.avatarMediaId &&
        defaultAvatar == other.defaultAvatar &&
        bannerMediaId == other.bannerMediaId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, handle.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, bio.hashCode);
    _$hash = $jc(_$hash, links.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, measurementSystem.hashCode);
    _$hash = $jc(_$hash, activityVisibility.hashCode);
    _$hash = $jc(_$hash, avatarMediaId.hashCode);
    _$hash = $jc(_$hash, defaultAvatar.hashCode);
    _$hash = $jc(_$hash, bannerMediaId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MeUpdate')
          ..add('handle', handle)
          ..add('displayName', displayName)
          ..add('bio', bio)
          ..add('links', links)
          ..add('locale', locale)
          ..add('measurementSystem', measurementSystem)
          ..add('activityVisibility', activityVisibility)
          ..add('avatarMediaId', avatarMediaId)
          ..add('defaultAvatar', defaultAvatar)
          ..add('bannerMediaId', bannerMediaId))
        .toString();
  }
}

class MeUpdateBuilder implements Builder<MeUpdate, MeUpdateBuilder> {
  _$MeUpdate? _$v;

  String? _handle;
  String? get handle => _$this._handle;
  set handle(String? handle) => _$this._handle = handle;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _bio;
  String? get bio => _$this._bio;
  set bio(String? bio) => _$this._bio = bio;

  ListBuilder<ProfileLink>? _links;
  ListBuilder<ProfileLink> get links =>
      _$this._links ??= ListBuilder<ProfileLink>();
  set links(ListBuilder<ProfileLink>? links) => _$this._links = links;

  String? _locale;
  String? get locale => _$this._locale;
  set locale(String? locale) => _$this._locale = locale;

  MeasurementSystem? _measurementSystem;
  MeasurementSystem? get measurementSystem => _$this._measurementSystem;
  set measurementSystem(MeasurementSystem? measurementSystem) =>
      _$this._measurementSystem = measurementSystem;

  ActivityVisibility? _activityVisibility;
  ActivityVisibility? get activityVisibility => _$this._activityVisibility;
  set activityVisibility(ActivityVisibility? activityVisibility) =>
      _$this._activityVisibility = activityVisibility;

  String? _avatarMediaId;
  String? get avatarMediaId => _$this._avatarMediaId;
  set avatarMediaId(String? avatarMediaId) =>
      _$this._avatarMediaId = avatarMediaId;

  DefaultAvatar? _defaultAvatar;
  DefaultAvatar? get defaultAvatar => _$this._defaultAvatar;
  set defaultAvatar(DefaultAvatar? defaultAvatar) =>
      _$this._defaultAvatar = defaultAvatar;

  String? _bannerMediaId;
  String? get bannerMediaId => _$this._bannerMediaId;
  set bannerMediaId(String? bannerMediaId) =>
      _$this._bannerMediaId = bannerMediaId;

  MeUpdateBuilder() {
    MeUpdate._defaults(this);
  }

  MeUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _handle = $v.handle;
      _displayName = $v.displayName;
      _bio = $v.bio;
      _links = $v.links?.toBuilder();
      _locale = $v.locale;
      _measurementSystem = $v.measurementSystem;
      _activityVisibility = $v.activityVisibility;
      _avatarMediaId = $v.avatarMediaId;
      _defaultAvatar = $v.defaultAvatar;
      _bannerMediaId = $v.bannerMediaId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MeUpdate other) {
    _$v = other as _$MeUpdate;
  }

  @override
  void update(void Function(MeUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MeUpdate build() => _build();

  _$MeUpdate _build() {
    _$MeUpdate _$result;
    try {
      _$result = _$v ??
          _$MeUpdate._(
            handle: handle,
            displayName: displayName,
            bio: bio,
            links: _links?.build(),
            locale: locale,
            measurementSystem: measurementSystem,
            activityVisibility: activityVisibility,
            avatarMediaId: avatarMediaId,
            defaultAvatar: defaultAvatar,
            bannerMediaId: bannerMediaId,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'links';
        _links?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MeUpdate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
