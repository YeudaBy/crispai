// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_device_remove_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PushDeviceRemoveIn extends PushDeviceRemoveIn {
  @override
  final String token;

  factory _$PushDeviceRemoveIn(
          [void Function(PushDeviceRemoveInBuilder)? updates]) =>
      (PushDeviceRemoveInBuilder()..update(updates))._build();

  _$PushDeviceRemoveIn._({required this.token}) : super._();
  @override
  PushDeviceRemoveIn rebuild(
          void Function(PushDeviceRemoveInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushDeviceRemoveInBuilder toBuilder() =>
      PushDeviceRemoveInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushDeviceRemoveIn && token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushDeviceRemoveIn')
          ..add('token', token))
        .toString();
  }
}

class PushDeviceRemoveInBuilder
    implements Builder<PushDeviceRemoveIn, PushDeviceRemoveInBuilder> {
  _$PushDeviceRemoveIn? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  PushDeviceRemoveInBuilder() {
    PushDeviceRemoveIn._defaults(this);
  }

  PushDeviceRemoveInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushDeviceRemoveIn other) {
    _$v = other as _$PushDeviceRemoveIn;
  }

  @override
  void update(void Function(PushDeviceRemoveInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushDeviceRemoveIn build() => _build();

  _$PushDeviceRemoveIn _build() {
    final _$result = _$v ??
        _$PushDeviceRemoveIn._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'PushDeviceRemoveIn', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
