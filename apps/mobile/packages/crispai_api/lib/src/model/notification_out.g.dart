// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationOut extends NotificationOut {
  @override
  final String id;
  @override
  final NotificationType type;
  @override
  final UserSummary? actor;
  @override
  final String? entityType;
  @override
  final String? entityId;
  @override
  final JsonObject data;
  @override
  final bool read;
  @override
  final DateTime createdAt;

  factory _$NotificationOut([void Function(NotificationOutBuilder)? updates]) =>
      (NotificationOutBuilder()..update(updates))._build();

  _$NotificationOut._(
      {required this.id,
      required this.type,
      this.actor,
      this.entityType,
      this.entityId,
      required this.data,
      required this.read,
      required this.createdAt})
      : super._();
  @override
  NotificationOut rebuild(void Function(NotificationOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationOutBuilder toBuilder() => NotificationOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationOut &&
        id == other.id &&
        type == other.type &&
        actor == other.actor &&
        entityType == other.entityType &&
        entityId == other.entityId &&
        data == other.data &&
        read == other.read &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, actor.hashCode);
    _$hash = $jc(_$hash, entityType.hashCode);
    _$hash = $jc(_$hash, entityId.hashCode);
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jc(_$hash, read.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationOut')
          ..add('id', id)
          ..add('type', type)
          ..add('actor', actor)
          ..add('entityType', entityType)
          ..add('entityId', entityId)
          ..add('data', data)
          ..add('read', read)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class NotificationOutBuilder
    implements Builder<NotificationOut, NotificationOutBuilder> {
  _$NotificationOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  NotificationType? _type;
  NotificationType? get type => _$this._type;
  set type(NotificationType? type) => _$this._type = type;

  UserSummaryBuilder? _actor;
  UserSummaryBuilder get actor => _$this._actor ??= UserSummaryBuilder();
  set actor(UserSummaryBuilder? actor) => _$this._actor = actor;

  String? _entityType;
  String? get entityType => _$this._entityType;
  set entityType(String? entityType) => _$this._entityType = entityType;

  String? _entityId;
  String? get entityId => _$this._entityId;
  set entityId(String? entityId) => _$this._entityId = entityId;

  JsonObject? _data;
  JsonObject? get data => _$this._data;
  set data(JsonObject? data) => _$this._data = data;

  bool? _read;
  bool? get read => _$this._read;
  set read(bool? read) => _$this._read = read;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  NotificationOutBuilder() {
    NotificationOut._defaults(this);
  }

  NotificationOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _actor = $v.actor?.toBuilder();
      _entityType = $v.entityType;
      _entityId = $v.entityId;
      _data = $v.data;
      _read = $v.read;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationOut other) {
    _$v = other as _$NotificationOut;
  }

  @override
  void update(void Function(NotificationOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationOut build() => _build();

  _$NotificationOut _build() {
    _$NotificationOut _$result;
    try {
      _$result = _$v ??
          _$NotificationOut._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'NotificationOut', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'NotificationOut', 'type'),
            actor: _actor?.build(),
            entityType: entityType,
            entityId: entityId,
            data: BuiltValueNullFieldError.checkNotNull(
                data, r'NotificationOut', 'data'),
            read: BuiltValueNullFieldError.checkNotNull(
                read, r'NotificationOut', 'read'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'NotificationOut', 'createdAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'actor';
        _actor?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NotificationOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
