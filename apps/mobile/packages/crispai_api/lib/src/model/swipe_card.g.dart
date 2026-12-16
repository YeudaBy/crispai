// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swipe_card.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SwipeCard extends SwipeCard {
  @override
  final RecipeSummary recipe;
  @override
  final String? category;
  @override
  final BuiltList<String> ingredients;
  @override
  final int ingredientCount;
  @override
  final int stepCount;
  @override
  final BuiltList<String> dietaryFlags;

  factory _$SwipeCard([void Function(SwipeCardBuilder)? updates]) =>
      (SwipeCardBuilder()..update(updates))._build();

  _$SwipeCard._(
      {required this.recipe,
      this.category,
      required this.ingredients,
      required this.ingredientCount,
      required this.stepCount,
      required this.dietaryFlags})
      : super._();
  @override
  SwipeCard rebuild(void Function(SwipeCardBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SwipeCardBuilder toBuilder() => SwipeCardBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SwipeCard &&
        recipe == other.recipe &&
        category == other.category &&
        ingredients == other.ingredients &&
        ingredientCount == other.ingredientCount &&
        stepCount == other.stepCount &&
        dietaryFlags == other.dietaryFlags;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, recipe.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, ingredients.hashCode);
    _$hash = $jc(_$hash, ingredientCount.hashCode);
    _$hash = $jc(_$hash, stepCount.hashCode);
    _$hash = $jc(_$hash, dietaryFlags.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SwipeCard')
          ..add('recipe', recipe)
          ..add('category', category)
          ..add('ingredients', ingredients)
          ..add('ingredientCount', ingredientCount)
          ..add('stepCount', stepCount)
          ..add('dietaryFlags', dietaryFlags))
        .toString();
  }
}

class SwipeCardBuilder implements Builder<SwipeCard, SwipeCardBuilder> {
  _$SwipeCard? _$v;

  RecipeSummaryBuilder? _recipe;
  RecipeSummaryBuilder get recipe => _$this._recipe ??= RecipeSummaryBuilder();
  set recipe(RecipeSummaryBuilder? recipe) => _$this._recipe = recipe;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  ListBuilder<String>? _ingredients;
  ListBuilder<String> get ingredients =>
      _$this._ingredients ??= ListBuilder<String>();
  set ingredients(ListBuilder<String>? ingredients) =>
      _$this._ingredients = ingredients;

  int? _ingredientCount;
  int? get ingredientCount => _$this._ingredientCount;
  set ingredientCount(int? ingredientCount) =>
      _$this._ingredientCount = ingredientCount;

  int? _stepCount;
  int? get stepCount => _$this._stepCount;
  set stepCount(int? stepCount) => _$this._stepCount = stepCount;

  ListBuilder<String>? _dietaryFlags;
  ListBuilder<String> get dietaryFlags =>
      _$this._dietaryFlags ??= ListBuilder<String>();
  set dietaryFlags(ListBuilder<String>? dietaryFlags) =>
      _$this._dietaryFlags = dietaryFlags;

  SwipeCardBuilder() {
    SwipeCard._defaults(this);
  }

  SwipeCardBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _recipe = $v.recipe.toBuilder();
      _category = $v.category;
      _ingredients = $v.ingredients.toBuilder();
      _ingredientCount = $v.ingredientCount;
      _stepCount = $v.stepCount;
      _dietaryFlags = $v.dietaryFlags.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SwipeCard other) {
    _$v = other as _$SwipeCard;
  }

  @override
  void update(void Function(SwipeCardBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SwipeCard build() => _build();

  _$SwipeCard _build() {
    _$SwipeCard _$result;
    try {
      _$result = _$v ??
          _$SwipeCard._(
            recipe: recipe.build(),
            category: category,
            ingredients: ingredients.build(),
            ingredientCount: BuiltValueNullFieldError.checkNotNull(
                ingredientCount, r'SwipeCard', 'ingredientCount'),
            stepCount: BuiltValueNullFieldError.checkNotNull(
                stepCount, r'SwipeCard', 'stepCount'),
            dietaryFlags: dietaryFlags.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'recipe';
        recipe.build();

        _$failedField = 'ingredients';
        ingredients.build();

        _$failedField = 'dietaryFlags';
        dietaryFlags.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SwipeCard', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
