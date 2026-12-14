// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'web_push_keys.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WebPushKeys extends WebPushKeys {
  @override
  final String p256dh;
  @override
  final String auth;

  factory _$WebPushKeys([void Function(WebPushKeysBuilder)? updates]) =>
      (WebPushKeysBuilder()..update(updates))._build();

  _$WebPushKeys._({required this.p256dh, required this.auth}) : super._();
  @override
  WebPushKeys rebuild(void Function(WebPushKeysBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WebPushKeysBuilder toBuilder() => WebPushKeysBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WebPushKeys && p256dh == other.p256dh && auth == other.auth;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, p256dh.hashCode);
    _$hash = $jc(_$hash, auth.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WebPushKeys')
          ..add('p256dh', p256dh)
          ..add('auth', auth))
        .toString();
  }
}

class WebPushKeysBuilder implements Builder<WebPushKeys, WebPushKeysBuilder> {
  _$WebPushKeys? _$v;

  String? _p256dh;
  String? get p256dh => _$this._p256dh;
  set p256dh(String? p256dh) => _$this._p256dh = p256dh;

  String? _auth;
  String? get auth => _$this._auth;
  set auth(String? auth) => _$this._auth = auth;

  WebPushKeysBuilder() {
    WebPushKeys._defaults(this);
  }

  WebPushKeysBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _p256dh = $v.p256dh;
      _auth = $v.auth;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WebPushKeys other) {
    _$v = other as _$WebPushKeys;
  }

  @override
  void update(void Function(WebPushKeysBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WebPushKeys build() => _build();

  _$WebPushKeys _build() {
    final _$result = _$v ??
        _$WebPushKeys._(
          p256dh: BuiltValueNullFieldError.checkNotNull(
              p256dh, r'WebPushKeys', 'p256dh'),
          auth: BuiltValueNullFieldError.checkNotNull(
              auth, r'WebPushKeys', 'auth'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
