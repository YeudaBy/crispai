// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_activity_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageActivityItem extends PageActivityItem {
  @override
  final BuiltList<ActivityItem> items;
  @override
  final String? nextCursor;

  factory _$PageActivityItem(
          [void Function(PageActivityItemBuilder)? updates]) =>
      (PageActivityItemBuilder()..update(updates))._build();

  _$PageActivityItem._({required this.items, this.nextCursor}) : super._();
  @override
  PageActivityItem rebuild(void Function(PageActivityItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageActivityItemBuilder toBuilder() =>
      PageActivityItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageActivityItem &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PageActivityItem')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageActivityItemBuilder
    implements Builder<PageActivityItem, PageActivityItemBuilder> {
  _$PageActivityItem? _$v;

  ListBuilder<ActivityItem>? _items;
  ListBuilder<ActivityItem> get items =>
      _$this._items ??= ListBuilder<ActivityItem>();
  set items(ListBuilder<ActivityItem>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageActivityItemBuilder() {
    PageActivityItem._defaults(this);
  }

  PageActivityItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageActivityItem other) {
    _$v = other as _$PageActivityItem;
  }

  @override
  void update(void Function(PageActivityItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageActivityItem build() => _build();

  _$PageActivityItem _build() {
    _$PageActivityItem _$result;
    try {
      _$result = _$v ??
          _$PageActivityItem._(
            items: items.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PageActivityItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
