// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_config.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PushConfig extends PushConfig {
  @override
  final WebPushConfig web;
  @override
  final bool android;

  factory _$PushConfig([void Function(PushConfigBuilder)? updates]) =>
      (PushConfigBuilder()..update(updates))._build();

  _$PushConfig._({required this.web, required this.android}) : super._();
  @override
  PushConfig rebuild(void Function(PushConfigBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushConfigBuilder toBuilder() => PushConfigBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushConfig && web == other.web && android == other.android;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, web.hashCode);
    _$hash = $jc(_$hash, android.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushConfig')
          ..add('web', web)
          ..add('android', android))
        .toString();
  }
}

class PushConfigBuilder implements Builder<PushConfig, PushConfigBuilder> {
  _$PushConfig? _$v;

  WebPushConfigBuilder? _web;
  WebPushConfigBuilder get web => _$this._web ??= WebPushConfigBuilder();
  set web(WebPushConfigBuilder? web) => _$this._web = web;

  bool? _android;
  bool? get android => _$this._android;
  set android(bool? android) => _$this._android = android;

  PushConfigBuilder() {
    PushConfig._defaults(this);
  }

  PushConfigBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _web = $v.web.toBuilder();
      _android = $v.android;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushConfig other) {
    _$v = other as _$PushConfig;
  }

  @override
  void update(void Function(PushConfigBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushConfig build() => _build();

  _$PushConfig _build() {
    _$PushConfig _$result;
    try {
      _$result = _$v ??
          _$PushConfig._(
            web: web.build(),
            android: BuiltValueNullFieldError.checkNotNull(
                android, r'PushConfig', 'android'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'web';
        web.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PushConfig', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
