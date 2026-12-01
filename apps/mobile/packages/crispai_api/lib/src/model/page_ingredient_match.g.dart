// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_ingredient_match.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageIngredientMatch extends PageIngredientMatch {
  @override
  final BuiltList<IngredientMatch> items;
  @override
  final String? nextCursor;

  factory _$PageIngredientMatch(
          [void Function(PageIngredientMatchBuilder)? updates]) =>
      (PageIngredientMatchBuilder()..update(updates))._build();

  _$PageIngredientMatch._({required this.items, this.nextCursor}) : super._();
  @override
  PageIngredientMatch rebuild(
          void Function(PageIngredientMatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageIngredientMatchBuilder toBuilder() =>
      PageIngredientMatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageIngredientMatch &&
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
    return (newBuiltValueToStringHelper(r'PageIngredientMatch')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageIngredientMatchBuilder
    implements Builder<PageIngredientMatch, PageIngredientMatchBuilder> {
  _$PageIngredientMatch? _$v;

  ListBuilder<IngredientMatch>? _items;
  ListBuilder<IngredientMatch> get items =>
      _$this._items ??= ListBuilder<IngredientMatch>();
  set items(ListBuilder<IngredientMatch>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageIngredientMatchBuilder() {
    PageIngredientMatch._defaults(this);
  }

  PageIngredientMatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageIngredientMatch other) {
    _$v = other as _$PageIngredientMatch;
  }

  @override
  void update(void Function(PageIngredientMatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageIngredientMatch build() => _build();

  _$PageIngredientMatch _build() {
    _$PageIngredientMatch _$result;
    try {
      _$result = _$v ??
          _$PageIngredientMatch._(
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
            r'PageIngredientMatch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
