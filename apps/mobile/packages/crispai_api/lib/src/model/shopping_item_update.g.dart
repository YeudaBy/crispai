// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ShoppingItemUpdate extends ShoppingItemUpdate {
  @override
  final bool? checked;
  @override
  final String? text;

  factory _$ShoppingItemUpdate(
          [void Function(ShoppingItemUpdateBuilder)? updates]) =>
      (ShoppingItemUpdateBuilder()..update(updates))._build();

  _$ShoppingItemUpdate._({this.checked, this.text}) : super._();
  @override
  ShoppingItemUpdate rebuild(
          void Function(ShoppingItemUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ShoppingItemUpdateBuilder toBuilder() =>
      ShoppingItemUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ShoppingItemUpdate &&
        checked == other.checked &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, checked.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ShoppingItemUpdate')
          ..add('checked', checked)
          ..add('text', text))
        .toString();
  }
}

class ShoppingItemUpdateBuilder
    implements Builder<ShoppingItemUpdate, ShoppingItemUpdateBuilder> {
  _$ShoppingItemUpdate? _$v;

  bool? _checked;
  bool? get checked => _$this._checked;
  set checked(bool? checked) => _$this._checked = checked;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  ShoppingItemUpdateBuilder() {
    ShoppingItemUpdate._defaults(this);
  }

  ShoppingItemUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _checked = $v.checked;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ShoppingItemUpdate other) {
    _$v = other as _$ShoppingItemUpdate;
  }

  @override
  void update(void Function(ShoppingItemUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ShoppingItemUpdate build() => _build();

  _$ShoppingItemUpdate _build() {
    final _$result = _$v ??
        _$ShoppingItemUpdate._(
          checked: checked,
          text: text,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
