// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_items_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ShoppingItemsIn extends ShoppingItemsIn {
  @override
  final BuiltList<ShoppingItemIn> items;

  factory _$ShoppingItemsIn([void Function(ShoppingItemsInBuilder)? updates]) =>
      (ShoppingItemsInBuilder()..update(updates))._build();

  _$ShoppingItemsIn._({required this.items}) : super._();
  @override
  ShoppingItemsIn rebuild(void Function(ShoppingItemsInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ShoppingItemsInBuilder toBuilder() => ShoppingItemsInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ShoppingItemsIn && items == other.items;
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
    return (newBuiltValueToStringHelper(r'ShoppingItemsIn')
          ..add('items', items))
        .toString();
  }
}

class ShoppingItemsInBuilder
    implements Builder<ShoppingItemsIn, ShoppingItemsInBuilder> {
  _$ShoppingItemsIn? _$v;

  ListBuilder<ShoppingItemIn>? _items;
  ListBuilder<ShoppingItemIn> get items =>
      _$this._items ??= ListBuilder<ShoppingItemIn>();
  set items(ListBuilder<ShoppingItemIn>? items) => _$this._items = items;

  ShoppingItemsInBuilder() {
    ShoppingItemsIn._defaults(this);
  }

  ShoppingItemsInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ShoppingItemsIn other) {
    _$v = other as _$ShoppingItemsIn;
  }

  @override
  void update(void Function(ShoppingItemsInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ShoppingItemsIn build() => _build();

  _$ShoppingItemsIn _build() {
    _$ShoppingItemsIn _$result;
    try {
      _$result = _$v ??
          _$ShoppingItemsIn._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ShoppingItemsIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
