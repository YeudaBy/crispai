// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_section_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientSectionIn extends IngredientSectionIn {
  @override
  final IngredientLineInId? id;
  @override
  final String? title;
  @override
  final BuiltList<IngredientLineIn>? items;

  factory _$IngredientSectionIn(
          [void Function(IngredientSectionInBuilder)? updates]) =>
      (IngredientSectionInBuilder()..update(updates))._build();

  _$IngredientSectionIn._({this.id, this.title, this.items}) : super._();
  @override
  IngredientSectionIn rebuild(
          void Function(IngredientSectionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientSectionInBuilder toBuilder() =>
      IngredientSectionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientSectionIn &&
        id == other.id &&
        title == other.title &&
        items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientSectionIn')
          ..add('id', id)
          ..add('title', title)
          ..add('items', items))
        .toString();
  }
}

class IngredientSectionInBuilder
    implements Builder<IngredientSectionIn, IngredientSectionInBuilder> {
  _$IngredientSectionIn? _$v;

  IngredientLineInIdBuilder? _id;
  IngredientLineInIdBuilder get id =>
      _$this._id ??= IngredientLineInIdBuilder();
  set id(IngredientLineInIdBuilder? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<IngredientLineIn>? _items;
  ListBuilder<IngredientLineIn> get items =>
      _$this._items ??= ListBuilder<IngredientLineIn>();
  set items(ListBuilder<IngredientLineIn>? items) => _$this._items = items;

  IngredientSectionInBuilder() {
    IngredientSectionIn._defaults(this);
  }

  IngredientSectionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id?.toBuilder();
      _title = $v.title;
      _items = $v.items?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientSectionIn other) {
    _$v = other as _$IngredientSectionIn;
  }

  @override
  void update(void Function(IngredientSectionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientSectionIn build() => _build();

  _$IngredientSectionIn _build() {
    _$IngredientSectionIn _$result;
    try {
      _$result = _$v ??
          _$IngredientSectionIn._(
            id: _id?.build(),
            title: title,
            items: _items?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'id';
        _id?.build();

        _$failedField = 'items';
        _items?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientSectionIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
