// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_device_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PushDeviceIn extends PushDeviceIn {
  @override
  final PushPlatform platform;
  @override
  final String token;
  @override
  final WebPushKeys? keys;

  factory _$PushDeviceIn([void Function(PushDeviceInBuilder)? updates]) =>
      (PushDeviceInBuilder()..update(updates))._build();

  _$PushDeviceIn._({required this.platform, required this.token, this.keys})
      : super._();
  @override
  PushDeviceIn rebuild(void Function(PushDeviceInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushDeviceInBuilder toBuilder() => PushDeviceInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushDeviceIn &&
        platform == other.platform &&
        token == other.token &&
        keys == other.keys;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jc(_$hash, keys.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushDeviceIn')
          ..add('platform', platform)
          ..add('token', token)
          ..add('keys', keys))
        .toString();
  }
}

class PushDeviceInBuilder
    implements Builder<PushDeviceIn, PushDeviceInBuilder> {
  _$PushDeviceIn? _$v;

  PushPlatform? _platform;
  PushPlatform? get platform => _$this._platform;
  set platform(PushPlatform? platform) => _$this._platform = platform;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  WebPushKeysBuilder? _keys;
  WebPushKeysBuilder get keys => _$this._keys ??= WebPushKeysBuilder();
  set keys(WebPushKeysBuilder? keys) => _$this._keys = keys;

  PushDeviceInBuilder() {
    PushDeviceIn._defaults(this);
  }

  PushDeviceInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _platform = $v.platform;
      _token = $v.token;
      _keys = $v.keys?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushDeviceIn other) {
    _$v = other as _$PushDeviceIn;
  }

  @override
  void update(void Function(PushDeviceInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushDeviceIn build() => _build();

  _$PushDeviceIn _build() {
    _$PushDeviceIn _$result;
    try {
      _$result = _$v ??
          _$PushDeviceIn._(
            platform: BuiltValueNullFieldError.checkNotNull(
                platform, r'PushDeviceIn', 'platform'),
            token: BuiltValueNullFieldError.checkNotNull(
                token, r'PushDeviceIn', 'token'),
            keys: _keys?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'keys';
        _keys?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PushDeviceIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
