// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_device_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PushDeviceList extends PushDeviceList {
  @override
  final BuiltList<PushDeviceOut> items;

  factory _$PushDeviceList([void Function(PushDeviceListBuilder)? updates]) =>
      (PushDeviceListBuilder()..update(updates))._build();

  _$PushDeviceList._({required this.items}) : super._();
  @override
  PushDeviceList rebuild(void Function(PushDeviceListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushDeviceListBuilder toBuilder() => PushDeviceListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushDeviceList && items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushDeviceList')..add('items', items))
        .toString();
  }
}

class PushDeviceListBuilder
    implements Builder<PushDeviceList, PushDeviceListBuilder> {
  _$PushDeviceList? _$v;

  ListBuilder<PushDeviceOut>? _items;
  ListBuilder<PushDeviceOut> get items =>
      _$this._items ??= ListBuilder<PushDeviceOut>();
  set items(ListBuilder<PushDeviceOut>? items) => _$this._items = items;

  PushDeviceListBuilder() {
    PushDeviceList._defaults(this);
  }

  PushDeviceListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushDeviceList other) {
    _$v = other as _$PushDeviceList;
  }

  @override
  void update(void Function(PushDeviceListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushDeviceList build() => _build();

  _$PushDeviceList _build() {
    _$PushDeviceList _$result;
    try {
      _$result = _$v ??
          _$PushDeviceList._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PushDeviceList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
