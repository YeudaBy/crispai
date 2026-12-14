// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'web_push_config.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WebPushConfig extends WebPushConfig {
  @override
  final bool enabled;
  @override
  final String? vapidPublicKey;

  factory _$WebPushConfig([void Function(WebPushConfigBuilder)? updates]) =>
      (WebPushConfigBuilder()..update(updates))._build();

  _$WebPushConfig._({required this.enabled, this.vapidPublicKey}) : super._();
  @override
  WebPushConfig rebuild(void Function(WebPushConfigBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WebPushConfigBuilder toBuilder() => WebPushConfigBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WebPushConfig &&
        enabled == other.enabled &&
        vapidPublicKey == other.vapidPublicKey;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, vapidPublicKey.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WebPushConfig')
          ..add('enabled', enabled)
          ..add('vapidPublicKey', vapidPublicKey))
        .toString();
  }
}

class WebPushConfigBuilder
    implements Builder<WebPushConfig, WebPushConfigBuilder> {
  _$WebPushConfig? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  String? _vapidPublicKey;
  String? get vapidPublicKey => _$this._vapidPublicKey;
  set vapidPublicKey(String? vapidPublicKey) =>
      _$this._vapidPublicKey = vapidPublicKey;

  WebPushConfigBuilder() {
    WebPushConfig._defaults(this);
  }

  WebPushConfigBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _vapidPublicKey = $v.vapidPublicKey;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WebPushConfig other) {
    _$v = other as _$WebPushConfig;
  }

  @override
  void update(void Function(WebPushConfigBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WebPushConfig build() => _build();

  _$WebPushConfig _build() {
    final _$result = _$v ??
        _$WebPushConfig._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'WebPushConfig', 'enabled'),
          vapidPublicKey: vapidPublicKey,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
