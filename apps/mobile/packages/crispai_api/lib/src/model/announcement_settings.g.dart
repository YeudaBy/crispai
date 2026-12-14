// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AnnouncementSettings extends AnnouncementSettings {
  @override
  final bool? inApp;
  @override
  final bool? push;
  @override
  final bool? email;

  factory _$AnnouncementSettings(
          [void Function(AnnouncementSettingsBuilder)? updates]) =>
      (AnnouncementSettingsBuilder()..update(updates))._build();

  _$AnnouncementSettings._({this.inApp, this.push, this.email}) : super._();
  @override
  AnnouncementSettings rebuild(
          void Function(AnnouncementSettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnnouncementSettingsBuilder toBuilder() =>
      AnnouncementSettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnnouncementSettings &&
        inApp == other.inApp &&
        push == other.push &&
        email == other.email;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, inApp.hashCode);
    _$hash = $jc(_$hash, push.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnnouncementSettings')
          ..add('inApp', inApp)
          ..add('push', push)
          ..add('email', email))
        .toString();
  }
}

class AnnouncementSettingsBuilder
    implements Builder<AnnouncementSettings, AnnouncementSettingsBuilder> {
  _$AnnouncementSettings? _$v;

  bool? _inApp;
  bool? get inApp => _$this._inApp;
  set inApp(bool? inApp) => _$this._inApp = inApp;

  bool? _push;
  bool? get push => _$this._push;
  set push(bool? push) => _$this._push = push;

  bool? _email;
  bool? get email => _$this._email;
  set email(bool? email) => _$this._email = email;

  AnnouncementSettingsBuilder() {
    AnnouncementSettings._defaults(this);
  }

  AnnouncementSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _inApp = $v.inApp;
      _push = $v.push;
      _email = $v.email;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnnouncementSettings other) {
    _$v = other as _$AnnouncementSettings;
  }

  @override
  void update(void Function(AnnouncementSettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnnouncementSettings build() => _build();

  _$AnnouncementSettings _build() {
    final _$result = _$v ??
        _$AnnouncementSettings._(
          inApp: inApp,
          push: push,
          email: email,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
