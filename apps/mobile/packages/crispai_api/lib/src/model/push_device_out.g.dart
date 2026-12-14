// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_device_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PushDeviceOut extends PushDeviceOut {
  @override
  final String id;
  @override
  final PushPlatform platform;
  @override
  final DateTime createdAt;
  @override
  final DateTime lastUsedAt;

  factory _$PushDeviceOut([void Function(PushDeviceOutBuilder)? updates]) =>
      (PushDeviceOutBuilder()..update(updates))._build();

  _$PushDeviceOut._(
      {required this.id,
      required this.platform,
      required this.createdAt,
      required this.lastUsedAt})
      : super._();
  @override
  PushDeviceOut rebuild(void Function(PushDeviceOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushDeviceOutBuilder toBuilder() => PushDeviceOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushDeviceOut &&
        id == other.id &&
        platform == other.platform &&
        createdAt == other.createdAt &&
        lastUsedAt == other.lastUsedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, lastUsedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushDeviceOut')
          ..add('id', id)
          ..add('platform', platform)
          ..add('createdAt', createdAt)
          ..add('lastUsedAt', lastUsedAt))
        .toString();
  }
}

class PushDeviceOutBuilder
    implements Builder<PushDeviceOut, PushDeviceOutBuilder> {
  _$PushDeviceOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  PushPlatform? _platform;
  PushPlatform? get platform => _$this._platform;
  set platform(PushPlatform? platform) => _$this._platform = platform;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _lastUsedAt;
  DateTime? get lastUsedAt => _$this._lastUsedAt;
  set lastUsedAt(DateTime? lastUsedAt) => _$this._lastUsedAt = lastUsedAt;

  PushDeviceOutBuilder() {
    PushDeviceOut._defaults(this);
  }

  PushDeviceOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _platform = $v.platform;
      _createdAt = $v.createdAt;
      _lastUsedAt = $v.lastUsedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushDeviceOut other) {
    _$v = other as _$PushDeviceOut;
  }

  @override
  void update(void Function(PushDeviceOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushDeviceOut build() => _build();

  _$PushDeviceOut _build() {
    final _$result = _$v ??
        _$PushDeviceOut._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'PushDeviceOut', 'id'),
          platform: BuiltValueNullFieldError.checkNotNull(
              platform, r'PushDeviceOut', 'platform'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'PushDeviceOut', 'createdAt'),
          lastUsedAt: BuiltValueNullFieldError.checkNotNull(
              lastUsedAt, r'PushDeviceOut', 'lastUsedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
