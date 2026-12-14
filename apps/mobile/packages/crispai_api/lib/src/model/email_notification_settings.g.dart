// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'email_notification_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EmailNotificationSettings extends EmailNotificationSettings {
  @override
  final bool? follow;
  @override
  final bool? like;
  @override
  final bool? comment;
  @override
  final bool? reply;
  @override
  final bool? mention;
  @override
  final bool? fork;
  @override
  final bool? cooked;

  factory _$EmailNotificationSettings(
          [void Function(EmailNotificationSettingsBuilder)? updates]) =>
      (EmailNotificationSettingsBuilder()..update(updates))._build();

  _$EmailNotificationSettings._(
      {this.follow,
      this.like,
      this.comment,
      this.reply,
      this.mention,
      this.fork,
      this.cooked})
      : super._();
  @override
  EmailNotificationSettings rebuild(
          void Function(EmailNotificationSettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EmailNotificationSettingsBuilder toBuilder() =>
      EmailNotificationSettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EmailNotificationSettings &&
        follow == other.follow &&
        like == other.like &&
        comment == other.comment &&
        reply == other.reply &&
        mention == other.mention &&
        fork == other.fork &&
        cooked == other.cooked;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, follow.hashCode);
    _$hash = $jc(_$hash, like.hashCode);
    _$hash = $jc(_$hash, comment.hashCode);
    _$hash = $jc(_$hash, reply.hashCode);
    _$hash = $jc(_$hash, mention.hashCode);
    _$hash = $jc(_$hash, fork.hashCode);
    _$hash = $jc(_$hash, cooked.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EmailNotificationSettings')
          ..add('follow', follow)
          ..add('like', like)
          ..add('comment', comment)
          ..add('reply', reply)
          ..add('mention', mention)
          ..add('fork', fork)
          ..add('cooked', cooked))
        .toString();
  }
}

class EmailNotificationSettingsBuilder
    implements
        Builder<EmailNotificationSettings, EmailNotificationSettingsBuilder> {
  _$EmailNotificationSettings? _$v;

  bool? _follow;
  bool? get follow => _$this._follow;
  set follow(bool? follow) => _$this._follow = follow;

  bool? _like;
  bool? get like => _$this._like;
  set like(bool? like) => _$this._like = like;

  bool? _comment;
  bool? get comment => _$this._comment;
  set comment(bool? comment) => _$this._comment = comment;

  bool? _reply;
  bool? get reply => _$this._reply;
  set reply(bool? reply) => _$this._reply = reply;

  bool? _mention;
  bool? get mention => _$this._mention;
  set mention(bool? mention) => _$this._mention = mention;

  bool? _fork;
  bool? get fork => _$this._fork;
  set fork(bool? fork) => _$this._fork = fork;

  bool? _cooked;
  bool? get cooked => _$this._cooked;
  set cooked(bool? cooked) => _$this._cooked = cooked;

  EmailNotificationSettingsBuilder() {
    EmailNotificationSettings._defaults(this);
  }

  EmailNotificationSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _follow = $v.follow;
      _like = $v.like;
      _comment = $v.comment;
      _reply = $v.reply;
      _mention = $v.mention;
      _fork = $v.fork;
      _cooked = $v.cooked;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EmailNotificationSettings other) {
    _$v = other as _$EmailNotificationSettings;
  }

  @override
  void update(void Function(EmailNotificationSettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EmailNotificationSettings build() => _build();

  _$EmailNotificationSettings _build() {
    final _$result = _$v ??
        _$EmailNotificationSettings._(
          follow: follow,
          like: like,
          comment: comment,
          reply: reply,
          mention: mention,
          fork: fork,
          cooked: cooked,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
