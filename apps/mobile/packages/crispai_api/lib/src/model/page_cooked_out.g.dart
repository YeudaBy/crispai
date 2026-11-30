// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_cooked_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageCookedOut extends PageCookedOut {
  @override
  final BuiltList<CookedOut> items;
  @override
  final String? nextCursor;

  factory _$PageCookedOut([void Function(PageCookedOutBuilder)? updates]) =>
      (PageCookedOutBuilder()..update(updates))._build();

  _$PageCookedOut._({required this.items, this.nextCursor}) : super._();
  @override
  PageCookedOut rebuild(void Function(PageCookedOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageCookedOutBuilder toBuilder() => PageCookedOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageCookedOut &&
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
    return (newBuiltValueToStringHelper(r'PageCookedOut')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageCookedOutBuilder
    implements Builder<PageCookedOut, PageCookedOutBuilder> {
  _$PageCookedOut? _$v;

  ListBuilder<CookedOut>? _items;
  ListBuilder<CookedOut> get items =>
      _$this._items ??= ListBuilder<CookedOut>();
  set items(ListBuilder<CookedOut>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageCookedOutBuilder() {
    PageCookedOut._defaults(this);
  }

  PageCookedOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageCookedOut other) {
    _$v = other as _$PageCookedOut;
  }

  @override
  void update(void Function(PageCookedOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageCookedOut build() => _build();

  _$PageCookedOut _build() {
    _$PageCookedOut _$result;
    try {
      _$result = _$v ??
          _$PageCookedOut._(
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
            r'PageCookedOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
