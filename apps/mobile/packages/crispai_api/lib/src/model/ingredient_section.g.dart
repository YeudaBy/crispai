// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_section.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientSection extends IngredientSection {
  @override
  final String id;
  @override
  final String? title;
  @override
  final BuiltList<IngredientLine> items;

  factory _$IngredientSection(
          [void Function(IngredientSectionBuilder)? updates]) =>
      (IngredientSectionBuilder()..update(updates))._build();

  _$IngredientSection._({required this.id, this.title, required this.items})
      : super._();
  @override
  IngredientSection rebuild(void Function(IngredientSectionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientSectionBuilder toBuilder() =>
      IngredientSectionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientSection &&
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
    return (newBuiltValueToStringHelper(r'IngredientSection')
          ..add('id', id)
          ..add('title', title)
          ..add('items', items))
        .toString();
  }
}

class IngredientSectionBuilder
    implements Builder<IngredientSection, IngredientSectionBuilder> {
  _$IngredientSection? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<IngredientLine>? _items;
  ListBuilder<IngredientLine> get items =>
      _$this._items ??= ListBuilder<IngredientLine>();
  set items(ListBuilder<IngredientLine>? items) => _$this._items = items;

  IngredientSectionBuilder() {
    IngredientSection._defaults(this);
  }

  IngredientSectionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientSection other) {
    _$v = other as _$IngredientSection;
  }

  @override
  void update(void Function(IngredientSectionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientSection build() => _build();

  _$IngredientSection _build() {
    _$IngredientSection _$result;
    try {
      _$result = _$v ??
          _$IngredientSection._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'IngredientSection', 'id'),
            title: title,
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientSection', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
