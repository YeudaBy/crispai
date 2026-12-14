// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AnnouncementIn extends AnnouncementIn {
  @override
  final String title;
  @override
  final String body;
  @override
  final String? url;
  @override
  final AnnouncementChannels? channels;
  @override
  final bool? onlyMe;

  factory _$AnnouncementIn([void Function(AnnouncementInBuilder)? updates]) =>
      (AnnouncementInBuilder()..update(updates))._build();

  _$AnnouncementIn._(
      {required this.title,
      required this.body,
      this.url,
      this.channels,
      this.onlyMe})
      : super._();
  @override
  AnnouncementIn rebuild(void Function(AnnouncementInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnnouncementInBuilder toBuilder() => AnnouncementInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnnouncementIn &&
        title == other.title &&
        body == other.body &&
        url == other.url &&
        channels == other.channels &&
        onlyMe == other.onlyMe;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, channels.hashCode);
    _$hash = $jc(_$hash, onlyMe.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnnouncementIn')
          ..add('title', title)
          ..add('body', body)
          ..add('url', url)
          ..add('channels', channels)
          ..add('onlyMe', onlyMe))
        .toString();
  }
}

class AnnouncementInBuilder
    implements Builder<AnnouncementIn, AnnouncementInBuilder> {
  _$AnnouncementIn? _$v;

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

  AnnouncementInBuilder() {
    AnnouncementIn._defaults(this);
  }

  AnnouncementInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _body = $v.body;
      _url = $v.url;
      _channels = $v.channels?.toBuilder();
      _onlyMe = $v.onlyMe;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnnouncementIn other) {
    _$v = other as _$AnnouncementIn;
  }

  @override
  void update(void Function(AnnouncementInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnnouncementIn build() => _build();

  _$AnnouncementIn _build() {
    _$AnnouncementIn _$result;
    try {
      _$result = _$v ??
          _$AnnouncementIn._(
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'AnnouncementIn', 'title'),
            body: BuiltValueNullFieldError.checkNotNull(
                body, r'AnnouncementIn', 'body'),
            url: url,
            channels: _channels?.build(),
            onlyMe: onlyMe,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'channels';
        _channels?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AnnouncementIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
