// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_read_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationsReadIn extends NotificationsReadIn {
  @override
  final BuiltList<String>? ids;

  factory _$NotificationsReadIn(
          [void Function(NotificationsReadInBuilder)? updates]) =>
      (NotificationsReadInBuilder()..update(updates))._build();

  _$NotificationsReadIn._({this.ids}) : super._();
  @override
  NotificationsReadIn rebuild(
          void Function(NotificationsReadInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationsReadInBuilder toBuilder() =>
      NotificationsReadInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationsReadIn && ids == other.ids;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, ids.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationsReadIn')
          ..add('ids', ids))
        .toString();
  }
}

class NotificationsReadInBuilder
    implements Builder<NotificationsReadIn, NotificationsReadInBuilder> {
  _$NotificationsReadIn? _$v;

  ListBuilder<String>? _ids;
  ListBuilder<String> get ids => _$this._ids ??= ListBuilder<String>();
  set ids(ListBuilder<String>? ids) => _$this._ids = ids;

  NotificationsReadInBuilder() {
    NotificationsReadIn._defaults(this);
  }

  NotificationsReadInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _ids = $v.ids?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationsReadIn other) {
    _$v = other as _$NotificationsReadIn;
  }

  @override
  void update(void Function(NotificationsReadInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationsReadIn build() => _build();

  _$NotificationsReadIn _build() {
    _$NotificationsReadIn _$result;
    try {
      _$result = _$v ??
          _$NotificationsReadIn._(
            ids: _ids?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ids';
        _ids?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NotificationsReadIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
