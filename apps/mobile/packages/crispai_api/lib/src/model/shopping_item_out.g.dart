// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ShoppingItemOut extends ShoppingItemOut {
  @override
  final String id;
  @override
  final String text;
  @override
  final String? recipeId;
  @override
  final String? recipeTitle;
  @override
  final bool checked;
  @override
  final DateTime createdAt;

  factory _$ShoppingItemOut([void Function(ShoppingItemOutBuilder)? updates]) =>
      (ShoppingItemOutBuilder()..update(updates))._build();

  _$ShoppingItemOut._(
      {required this.id,
      required this.text,
      this.recipeId,
      this.recipeTitle,
      required this.checked,
      required this.createdAt})
      : super._();
  @override
  ShoppingItemOut rebuild(void Function(ShoppingItemOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ShoppingItemOutBuilder toBuilder() => ShoppingItemOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ShoppingItemOut &&
        id == other.id &&
        text == other.text &&
        recipeId == other.recipeId &&
        recipeTitle == other.recipeTitle &&
        checked == other.checked &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jc(_$hash, recipeTitle.hashCode);
    _$hash = $jc(_$hash, checked.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ShoppingItemOut')
          ..add('id', id)
          ..add('text', text)
          ..add('recipeId', recipeId)
          ..add('recipeTitle', recipeTitle)
          ..add('checked', checked)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class ShoppingItemOutBuilder
    implements Builder<ShoppingItemOut, ShoppingItemOutBuilder> {
  _$ShoppingItemOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  String? _recipeTitle;
  String? get recipeTitle => _$this._recipeTitle;
  set recipeTitle(String? recipeTitle) => _$this._recipeTitle = recipeTitle;

  bool? _checked;
  bool? get checked => _$this._checked;
  set checked(bool? checked) => _$this._checked = checked;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ShoppingItemOutBuilder() {
    ShoppingItemOut._defaults(this);
  }

  ShoppingItemOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _text = $v.text;
      _recipeId = $v.recipeId;
      _recipeTitle = $v.recipeTitle;
      _checked = $v.checked;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ShoppingItemOut other) {
    _$v = other as _$ShoppingItemOut;
  }

  @override
  void update(void Function(ShoppingItemOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ShoppingItemOut build() => _build();

  _$ShoppingItemOut _build() {
    final _$result = _$v ??
        _$ShoppingItemOut._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ShoppingItemOut', 'id'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'ShoppingItemOut', 'text'),
          recipeId: recipeId,
          recipeTitle: recipeTitle,
          checked: BuiltValueNullFieldError.checkNotNull(
              checked, r'ShoppingItemOut', 'checked'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'ShoppingItemOut', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
