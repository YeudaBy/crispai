// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AnnouncementOut extends AnnouncementOut {
  @override
  final String id;
  @override
  final String title;
  @override
  final String body;
  @override
  final String? url;
  @override
  final AnnouncementChannels channels;
  @override
  final bool onlyMe;
  @override
  final int recipients;
  @override
  final DateTime createdAt;
  @override
  final DateTime? sentAt;

  factory _$AnnouncementOut([void Function(AnnouncementOutBuilder)? updates]) =>
      (AnnouncementOutBuilder()..update(updates))._build();

  _$AnnouncementOut._(
      {required this.id,
      required this.title,
      required this.body,
      this.url,
      required this.channels,
      required this.onlyMe,
      required this.recipients,
      required this.createdAt,
      this.sentAt})
      : super._();
  @override
  AnnouncementOut rebuild(void Function(AnnouncementOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnnouncementOutBuilder toBuilder() => AnnouncementOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnnouncementOut &&
        id == other.id &&
        title == other.title &&
        body == other.body &&
        url == other.url &&
        channels == other.channels &&
        onlyMe == other.onlyMe &&
        recipients == other.recipients &&
        createdAt == other.createdAt &&
        sentAt == other.sentAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, channels.hashCode);
    _$hash = $jc(_$hash, onlyMe.hashCode);
    _$hash = $jc(_$hash, recipients.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, sentAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnnouncementOut')
          ..add('id', id)
          ..add('title', title)
          ..add('body', body)
          ..add('url', url)
          ..add('channels', channels)
          ..add('onlyMe', onlyMe)
          ..add('recipients', recipients)
          ..add('createdAt', createdAt)
          ..add('sentAt', sentAt))
        .toString();
  }
}

class AnnouncementOutBuilder
    implements Builder<AnnouncementOut, AnnouncementOutBuilder> {
  _$AnnouncementOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  AnnouncementChannelsBuilder? _channels;
  AnnouncementChannelsBuilder get channels =>
      _$this._channels ??= AnnouncementChannelsBuilder();
  set channels(AnnouncementChannelsBuilder? channels) =>
      _$this._channels = channels;

  bool? _onlyMe;
  bool? get onlyMe => _$this._onlyMe;
  set onlyMe(bool? onlyMe) => _$this._onlyMe = onlyMe;

  int? _recipients;
  int? get recipients => _$this._recipients;
  set recipients(int? recipients) => _$this._recipients = recipients;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _sentAt;
  DateTime? get sentAt => _$this._sentAt;
  set sentAt(DateTime? sentAt) => _$this._sentAt = sentAt;

  AnnouncementOutBuilder() {
    AnnouncementOut._defaults(this);
  }

  AnnouncementOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _body = $v.body;
      _url = $v.url;
      _channels = $v.channels.toBuilder();
      _onlyMe = $v.onlyMe;
      _recipients = $v.recipients;
      _createdAt = $v.createdAt;
      _sentAt = $v.sentAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnnouncementOut other) {
    _$v = other as _$AnnouncementOut;
  }

  @override
  void update(void Function(AnnouncementOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnnouncementOut build() => _build();

  _$AnnouncementOut _build() {
    _$AnnouncementOut _$result;
    try {
      _$result = _$v ??
          _$AnnouncementOut._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AnnouncementOut', 'id'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'AnnouncementOut', 'title'),
            body: BuiltValueNullFieldError.checkNotNull(
                body, r'AnnouncementOut', 'body'),
            url: url,
            channels: channels.build(),
            onlyMe: BuiltValueNullFieldError.checkNotNull(
                onlyMe, r'AnnouncementOut', 'onlyMe'),
            recipients: BuiltValueNullFieldError.checkNotNull(
                recipients, r'AnnouncementOut', 'recipients'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AnnouncementOut', 'createdAt'),
            sentAt: sentAt,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'channels';
        channels.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AnnouncementOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
