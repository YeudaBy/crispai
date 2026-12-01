// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_match.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientMatch extends IngredientMatch {
  @override
  final RecipeSummary recipe;
  @override
  final BuiltList<String> matched;
  @override
  final int missingCount;
  @override
  final int totalCount;

  factory _$IngredientMatch([void Function(IngredientMatchBuilder)? updates]) =>
      (IngredientMatchBuilder()..update(updates))._build();

  _$IngredientMatch._(
      {required this.recipe,
      required this.matched,
      required this.missingCount,
      required this.totalCount})
      : super._();
  @override
  IngredientMatch rebuild(void Function(IngredientMatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientMatchBuilder toBuilder() => IngredientMatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientMatch &&
        recipe == other.recipe &&
        matched == other.matched &&
        missingCount == other.missingCount &&
        totalCount == other.totalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, recipe.hashCode);
    _$hash = $jc(_$hash, matched.hashCode);
    _$hash = $jc(_$hash, missingCount.hashCode);
    _$hash = $jc(_$hash, totalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientMatch')
          ..add('recipe', recipe)
          ..add('matched', matched)
          ..add('missingCount', missingCount)
          ..add('totalCount', totalCount))
        .toString();
  }
}

class IngredientMatchBuilder
    implements Builder<IngredientMatch, IngredientMatchBuilder> {
  _$IngredientMatch? _$v;

  RecipeSummaryBuilder? _recipe;
  RecipeSummaryBuilder get recipe => _$this._recipe ??= RecipeSummaryBuilder();
  set recipe(RecipeSummaryBuilder? recipe) => _$this._recipe = recipe;

  ListBuilder<String>? _matched;
  ListBuilder<String> get matched => _$this._matched ??= ListBuilder<String>();
  set matched(ListBuilder<String>? matched) => _$this._matched = matched;

  int? _missingCount;
  int? get missingCount => _$this._missingCount;
  set missingCount(int? missingCount) => _$this._missingCount = missingCount;

  int? _totalCount;
  int? get totalCount => _$this._totalCount;
  set totalCount(int? totalCount) => _$this._totalCount = totalCount;

  IngredientMatchBuilder() {
    IngredientMatch._defaults(this);
  }

  IngredientMatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _recipe = $v.recipe.toBuilder();
      _matched = $v.matched.toBuilder();
      _missingCount = $v.missingCount;
      _totalCount = $v.totalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientMatch other) {
    _$v = other as _$IngredientMatch;
  }

  @override
  void update(void Function(IngredientMatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientMatch build() => _build();

  _$IngredientMatch _build() {
    _$IngredientMatch _$result;
    try {
      _$result = _$v ??
          _$IngredientMatch._(
            recipe: recipe.build(),
            matched: matched.build(),
            missingCount: BuiltValueNullFieldError.checkNotNull(
                missingCount, r'IngredientMatch', 'missingCount'),
            totalCount: BuiltValueNullFieldError.checkNotNull(
                totalCount, r'IngredientMatch', 'totalCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'recipe';
        recipe.build();
        _$failedField = 'matched';
        matched.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientMatch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
