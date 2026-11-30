// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_user_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageUserSummary extends PageUserSummary {
  @override
  final BuiltList<UserSummary> items;
  @override
  final String? nextCursor;

  factory _$PageUserSummary([void Function(PageUserSummaryBuilder)? updates]) =>
      (PageUserSummaryBuilder()..update(updates))._build();

  _$PageUserSummary._({required this.items, this.nextCursor}) : super._();
  @override
  PageUserSummary rebuild(void Function(PageUserSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageUserSummaryBuilder toBuilder() => PageUserSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageUserSummary &&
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
    return (newBuiltValueToStringHelper(r'PageUserSummary')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageUserSummaryBuilder
    implements Builder<PageUserSummary, PageUserSummaryBuilder> {
  _$PageUserSummary? _$v;

  ListBuilder<UserSummary>? _items;
  ListBuilder<UserSummary> get items =>
      _$this._items ??= ListBuilder<UserSummary>();
  set items(ListBuilder<UserSummary>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageUserSummaryBuilder() {
    PageUserSummary._defaults(this);
  }

  PageUserSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageUserSummary other) {
    _$v = other as _$PageUserSummary;
  }

  @override
  void update(void Function(PageUserSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageUserSummary build() => _build();

  _$PageUserSummary _build() {
    _$PageUserSummary _$result;
    try {
      _$result = _$v ??
          _$PageUserSummary._(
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
            r'PageUserSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
