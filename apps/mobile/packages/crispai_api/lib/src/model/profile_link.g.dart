// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_link.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProfileLink extends ProfileLink {
  @override
  final String label;
  @override
  final String url;

  factory _$ProfileLink([void Function(ProfileLinkBuilder)? updates]) =>
      (ProfileLinkBuilder()..update(updates))._build();

  _$ProfileLink._({required this.label, required this.url}) : super._();
  @override
  ProfileLink rebuild(void Function(ProfileLinkBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProfileLinkBuilder toBuilder() => ProfileLinkBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProfileLink && label == other.label && url == other.url;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProfileLink')
          ..add('label', label)
          ..add('url', url))
        .toString();
  }
}

class ProfileLinkBuilder implements Builder<ProfileLink, ProfileLinkBuilder> {
  _$ProfileLink? _$v;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  ProfileLinkBuilder() {
    ProfileLink._defaults(this);
  }

  ProfileLinkBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _label = $v.label;
      _url = $v.url;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProfileLink other) {
    _$v = other as _$ProfileLink;
  }

  @override
  void update(void Function(ProfileLinkBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProfileLink build() => _build();

  _$ProfileLink _build() {
    final _$result = _$v ??
        _$ProfileLink._(
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'ProfileLink', 'label'),
          url:
              BuiltValueNullFieldError.checkNotNull(url, r'ProfileLink', 'url'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
