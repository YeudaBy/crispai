// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swipe_deck.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SwipeDeck extends SwipeDeck {
  @override
  final BuiltList<SwipeCard> items;

  factory _$SwipeDeck([void Function(SwipeDeckBuilder)? updates]) =>
      (SwipeDeckBuilder()..update(updates))._build();

  _$SwipeDeck._({required this.items}) : super._();
  @override
  SwipeDeck rebuild(void Function(SwipeDeckBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SwipeDeckBuilder toBuilder() => SwipeDeckBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SwipeDeck && items == other.items;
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
    return (newBuiltValueToStringHelper(r'SwipeDeck')..add('items', items))
        .toString();
  }
}

class SwipeDeckBuilder implements Builder<SwipeDeck, SwipeDeckBuilder> {
  _$SwipeDeck? _$v;

  ListBuilder<SwipeCard>? _items;
  ListBuilder<SwipeCard> get items =>
      _$this._items ??= ListBuilder<SwipeCard>();
  set items(ListBuilder<SwipeCard>? items) => _$this._items = items;

  SwipeDeckBuilder() {
    SwipeDeck._defaults(this);
  }

  SwipeDeckBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SwipeDeck other) {
    _$v = other as _$SwipeDeck;
  }

  @override
  void update(void Function(SwipeDeckBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SwipeDeck build() => _build();

  _$SwipeDeck _build() {
    _$SwipeDeck _$result;
    try {
      _$result = _$v ??
          _$SwipeDeck._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SwipeDeck', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
