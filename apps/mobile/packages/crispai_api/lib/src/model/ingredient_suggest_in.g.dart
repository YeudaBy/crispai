// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_suggest_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientSuggestIn extends IngredientSuggestIn {
  @override
  final String name;
  @override
  final String? category;

  factory _$IngredientSuggestIn(
          [void Function(IngredientSuggestInBuilder)? updates]) =>
      (IngredientSuggestInBuilder()..update(updates))._build();

  _$IngredientSuggestIn._({required this.name, this.category}) : super._();
  @override
  IngredientSuggestIn rebuild(
          void Function(IngredientSuggestInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientSuggestInBuilder toBuilder() =>
      IngredientSuggestInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientSuggestIn &&
        name == other.name &&
        category == other.category;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientSuggestIn')
          ..add('name', name)
          ..add('category', category))
        .toString();
  }
}

class IngredientSuggestInBuilder
    implements Builder<IngredientSuggestIn, IngredientSuggestInBuilder> {
  _$IngredientSuggestIn? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  IngredientSuggestInBuilder() {
    IngredientSuggestIn._defaults(this);
  }

  IngredientSuggestInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _category = $v.category;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientSuggestIn other) {
    _$v = other as _$IngredientSuggestIn;
  }

  @override
  void update(void Function(IngredientSuggestInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientSuggestIn build() => _build();

  _$IngredientSuggestIn _build() {
    final _$result = _$v ??
        _$IngredientSuggestIn._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'IngredientSuggestIn', 'name'),
          category: category,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
