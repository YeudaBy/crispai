// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_recipe_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageRecipeSummary extends PageRecipeSummary {
  @override
  final BuiltList<RecipeSummary> items;
  @override
  final String? nextCursor;

  factory _$PageRecipeSummary(
          [void Function(PageRecipeSummaryBuilder)? updates]) =>
      (PageRecipeSummaryBuilder()..update(updates))._build();

  _$PageRecipeSummary._({required this.items, this.nextCursor}) : super._();
  @override
  PageRecipeSummary rebuild(void Function(PageRecipeSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageRecipeSummaryBuilder toBuilder() =>
      PageRecipeSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageRecipeSummary &&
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
    return (newBuiltValueToStringHelper(r'PageRecipeSummary')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageRecipeSummaryBuilder
    implements Builder<PageRecipeSummary, PageRecipeSummaryBuilder> {
  _$PageRecipeSummary? _$v;

  ListBuilder<RecipeSummary>? _items;
  ListBuilder<RecipeSummary> get items =>
      _$this._items ??= ListBuilder<RecipeSummary>();
  set items(ListBuilder<RecipeSummary>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageRecipeSummaryBuilder() {
    PageRecipeSummary._defaults(this);
  }

  PageRecipeSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageRecipeSummary other) {
    _$v = other as _$PageRecipeSummary;
  }

  @override
  void update(void Function(PageRecipeSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageRecipeSummary build() => _build();

  _$PageRecipeSummary _build() {
    _$PageRecipeSummary _$result;
    try {
      _$result = _$v ??
          _$PageRecipeSummary._(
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
            r'PageRecipeSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
