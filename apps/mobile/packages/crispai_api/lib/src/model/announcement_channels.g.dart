// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_channels.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AnnouncementChannels extends AnnouncementChannels {
  @override
  final bool? inApp;
  @override
  final bool? push;
  @override
  final bool? email;

  factory _$AnnouncementChannels(
          [void Function(AnnouncementChannelsBuilder)? updates]) =>
      (AnnouncementChannelsBuilder()..update(updates))._build();

  _$AnnouncementChannels._({this.inApp, this.push, this.email}) : super._();
  @override
  AnnouncementChannels rebuild(
          void Function(AnnouncementChannelsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnnouncementChannelsBuilder toBuilder() =>
      AnnouncementChannelsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnnouncementChannels &&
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
    return (newBuiltValueToStringHelper(r'AnnouncementChannels')
          ..add('inApp', inApp)
          ..add('push', push)
          ..add('email', email))
        .toString();
  }
}

class AnnouncementChannelsBuilder
    implements Builder<AnnouncementChannels, AnnouncementChannelsBuilder> {
  _$AnnouncementChannels? _$v;

  bool? _inApp;
  bool? get inApp => _$this._inApp;
  set inApp(bool? inApp) => _$this._inApp = inApp;

  bool? _push;
  bool? get push => _$this._push;
  set push(bool? push) => _$this._push = push;

  bool? _email;
  bool? get email => _$this._email;
  set email(bool? email) => _$this._email = email;

  AnnouncementChannelsBuilder() {
    AnnouncementChannels._defaults(this);
  }

  AnnouncementChannelsBuilder get _$this {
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
  void replace(AnnouncementChannels other) {
    _$v = other as _$AnnouncementChannels;
  }

  @override
  void update(void Function(AnnouncementChannelsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnnouncementChannels build() => _build();

  _$AnnouncementChannels _build() {
    final _$result = _$v ??
        _$AnnouncementChannels._(
          inApp: inApp,
          push: push,
          email: email,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
