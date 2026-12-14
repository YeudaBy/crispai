// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_audience.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AnnouncementAudience extends AnnouncementAudience {
  @override
  final int inApp;
  @override
  final int push;
  @override
  final int email;
  @override
  final bool pushAvailable;

  factory _$AnnouncementAudience(
          [void Function(AnnouncementAudienceBuilder)? updates]) =>
      (AnnouncementAudienceBuilder()..update(updates))._build();

  _$AnnouncementAudience._(
      {required this.inApp,
      required this.push,
      required this.email,
      required this.pushAvailable})
      : super._();
  @override
  AnnouncementAudience rebuild(
          void Function(AnnouncementAudienceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnnouncementAudienceBuilder toBuilder() =>
      AnnouncementAudienceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnnouncementAudience &&
        inApp == other.inApp &&
        push == other.push &&
        email == other.email &&
        pushAvailable == other.pushAvailable;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, inApp.hashCode);
    _$hash = $jc(_$hash, push.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, pushAvailable.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnnouncementAudience')
          ..add('inApp', inApp)
          ..add('push', push)
          ..add('email', email)
          ..add('pushAvailable', pushAvailable))
        .toString();
  }
}

class AnnouncementAudienceBuilder
    implements Builder<AnnouncementAudience, AnnouncementAudienceBuilder> {
  _$AnnouncementAudience? _$v;

  int? _inApp;
  int? get inApp => _$this._inApp;
  set inApp(int? inApp) => _$this._inApp = inApp;

  int? _push;
  int? get push => _$this._push;
  set push(int? push) => _$this._push = push;

  int? _email;
  int? get email => _$this._email;
  set email(int? email) => _$this._email = email;

  bool? _pushAvailable;
  bool? get pushAvailable => _$this._pushAvailable;
  set pushAvailable(bool? pushAvailable) =>
      _$this._pushAvailable = pushAvailable;

  AnnouncementAudienceBuilder() {
    AnnouncementAudience._defaults(this);
  }

  AnnouncementAudienceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _inApp = $v.inApp;
      _push = $v.push;
      _email = $v.email;
      _pushAvailable = $v.pushAvailable;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnnouncementAudience other) {
    _$v = other as _$AnnouncementAudience;
  }

  @override
  void update(void Function(AnnouncementAudienceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnnouncementAudience build() => _build();

  _$AnnouncementAudience _build() {
    final _$result = _$v ??
        _$AnnouncementAudience._(
          inApp: BuiltValueNullFieldError.checkNotNull(
              inApp, r'AnnouncementAudience', 'inApp'),
          push: BuiltValueNullFieldError.checkNotNull(
              push, r'AnnouncementAudience', 'push'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AnnouncementAudience', 'email'),
          pushAvailable: BuiltValueNullFieldError.checkNotNull(
              pushAvailable, r'AnnouncementAudience', 'pushAvailable'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
