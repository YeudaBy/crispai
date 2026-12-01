// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ShoppingItemIn extends ShoppingItemIn {
  @override
  final String text;
  @override
  final String? recipeId;

  factory _$ShoppingItemIn([void Function(ShoppingItemInBuilder)? updates]) =>
      (ShoppingItemInBuilder()..update(updates))._build();

  _$ShoppingItemIn._({required this.text, this.recipeId}) : super._();
  @override
  ShoppingItemIn rebuild(void Function(ShoppingItemInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ShoppingItemInBuilder toBuilder() => ShoppingItemInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ShoppingItemIn &&
        text == other.text &&
        recipeId == other.recipeId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ShoppingItemIn')
          ..add('text', text)
          ..add('recipeId', recipeId))
        .toString();
  }
}

class ShoppingItemInBuilder
    implements Builder<ShoppingItemIn, ShoppingItemInBuilder> {
  _$ShoppingItemIn? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  ShoppingItemInBuilder() {
    ShoppingItemIn._defaults(this);
  }

  ShoppingItemInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _recipeId = $v.recipeId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ShoppingItemIn other) {
    _$v = other as _$ShoppingItemIn;
  }

  @override
  void update(void Function(ShoppingItemInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ShoppingItemIn build() => _build();

  _$ShoppingItemIn _build() {
    final _$result = _$v ??
        _$ShoppingItemIn._(
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'ShoppingItemIn', 'text'),
          recipeId: recipeId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
