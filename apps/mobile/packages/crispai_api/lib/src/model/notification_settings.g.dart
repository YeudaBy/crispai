// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationSettings extends NotificationSettings {
  @override
  final InAppNotificationSettings? inApp;

  factory _$NotificationSettings(
          [void Function(NotificationSettingsBuilder)? updates]) =>
      (NotificationSettingsBuilder()..update(updates))._build();

  _$NotificationSettings._({this.inApp}) : super._();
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
    return other is NotificationSettings && inApp == other.inApp;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, inApp.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationSettings')
          ..add('inApp', inApp))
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

  NotificationSettingsBuilder() {
    NotificationSettings._defaults(this);
  }

  NotificationSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _inApp = $v.inApp?.toBuilder();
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
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'inApp';
        _inApp?.build();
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
