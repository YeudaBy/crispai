// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationSettings extends NotificationSettings {
  @override
  final InAppNotificationSettings? inApp;
  @override
  final PushNotificationSettings? push;
  @override
  final EmailNotificationSettings? email;
  @override
  final AnnouncementSettings? announcements;
  @override
  final QuietHours? quietHours;

  factory _$NotificationSettings(
          [void Function(NotificationSettingsBuilder)? updates]) =>
      (NotificationSettingsBuilder()..update(updates))._build();

  _$NotificationSettings._(
      {this.inApp, this.push, this.email, this.announcements, this.quietHours})
      : super._();
  @override
  NotificationSettings rebuild(
          void Function(NotificationSettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationSettingsBuilder toBuilder() =>
      NotificationSettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationSettings &&
        inApp == other.inApp &&
        push == other.push &&
        email == other.email &&
        announcements == other.announcements &&
        quietHours == other.quietHours;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, inApp.hashCode);
    _$hash = $jc(_$hash, push.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, announcements.hashCode);
    _$hash = $jc(_$hash, quietHours.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationSettings')
          ..add('inApp', inApp)
          ..add('push', push)
          ..add('email', email)
          ..add('announcements', announcements)
          ..add('quietHours', quietHours))
        .toString();
  }
}

class NotificationSettingsBuilder
    implements Builder<NotificationSettings, NotificationSettingsBuilder> {
  _$NotificationSettings? _$v;

  InAppNotificationSettingsBuilder? _inApp;
  InAppNotificationSettingsBuilder get inApp =>
      _$this._inApp ??= InAppNotificationSettingsBuilder();
  set inApp(InAppNotificationSettingsBuilder? inApp) => _$this._inApp = inApp;

  PushNotificationSettingsBuilder? _push;
  PushNotificationSettingsBuilder get push =>
      _$this._push ??= PushNotificationSettingsBuilder();
  set push(PushNotificationSettingsBuilder? push) => _$this._push = push;

  EmailNotificationSettingsBuilder? _email;
  EmailNotificationSettingsBuilder get email =>
      _$this._email ??= EmailNotificationSettingsBuilder();
  set email(EmailNotificationSettingsBuilder? email) => _$this._email = email;

  AnnouncementSettingsBuilder? _announcements;
  AnnouncementSettingsBuilder get announcements =>
      _$this._announcements ??= AnnouncementSettingsBuilder();
  set announcements(AnnouncementSettingsBuilder? announcements) =>
      _$this._announcements = announcements;

  QuietHoursBuilder? _quietHours;
  QuietHoursBuilder get quietHours =>
      _$this._quietHours ??= QuietHoursBuilder();
  set quietHours(QuietHoursBuilder? quietHours) =>
      _$this._quietHours = quietHours;

  NotificationSettingsBuilder() {
    NotificationSettings._defaults(this);
  }

  NotificationSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _inApp = $v.inApp?.toBuilder();
      _push = $v.push?.toBuilder();
      _email = $v.email?.toBuilder();
      _announcements = $v.announcements?.toBuilder();
      _quietHours = $v.quietHours?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationSettings other) {
    _$v = other as _$NotificationSettings;
  }

  @override
  void update(void Function(NotificationSettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationSettings build() => _build();

  _$NotificationSettings _build() {
    _$NotificationSettings _$result;
    try {
      _$result = _$v ??
          _$NotificationSettings._(
            inApp: _inApp?.build(),
            push: _push?.build(),
            email: _email?.build(),
            announcements: _announcements?.build(),
            quietHours: _quietHours?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'inApp';
        _inApp?.build();
        _$failedField = 'push';
        _push?.build();
        _$failedField = 'email';
        _email?.build();
        _$failedField = 'announcements';
        _announcements?.build();
        _$failedField = 'quietHours';
        _quietHours?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NotificationSettings', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
