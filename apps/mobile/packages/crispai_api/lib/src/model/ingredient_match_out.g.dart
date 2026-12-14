// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_match_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientMatchOut extends IngredientMatchOut {
  @override
  final String text;
  @override
  final IngredientRef? ingredient;
  @override
  final num? confidence;

  factory _$IngredientMatchOut(
          [void Function(IngredientMatchOutBuilder)? updates]) =>
      (IngredientMatchOutBuilder()..update(updates))._build();

  _$IngredientMatchOut._({required this.text, this.ingredient, this.confidence})
      : super._();
  @override
  IngredientMatchOut rebuild(
          void Function(IngredientMatchOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientMatchOutBuilder toBuilder() =>
      IngredientMatchOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientMatchOut &&
        text == other.text &&
        ingredient == other.ingredient &&
        confidence == other.confidence;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, ingredient.hashCode);
    _$hash = $jc(_$hash, confidence.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientMatchOut')
          ..add('text', text)
          ..add('ingredient', ingredient)
          ..add('confidence', confidence))
        .toString();
  }
}

class IngredientMatchOutBuilder
    implements Builder<IngredientMatchOut, IngredientMatchOutBuilder> {
  _$IngredientMatchOut? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  IngredientRefBuilder? _ingredient;
  IngredientRefBuilder get ingredient =>
      _$this._ingredient ??= IngredientRefBuilder();
  set ingredient(IngredientRefBuilder? ingredient) =>
      _$this._ingredient = ingredient;

  num? _confidence;
  num? get confidence => _$this._confidence;
  set confidence(num? confidence) => _$this._confidence = confidence;

  IngredientMatchOutBuilder() {
    IngredientMatchOut._defaults(this);
  }

  IngredientMatchOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _ingredient = $v.ingredient?.toBuilder();
      _confidence = $v.confidence;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientMatchOut other) {
    _$v = other as _$IngredientMatchOut;
  }

  @override
  void update(void Function(IngredientMatchOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientMatchOut build() => _build();

  _$IngredientMatchOut _build() {
    _$IngredientMatchOut _$result;
    try {
      _$result = _$v ??
          _$IngredientMatchOut._(
            text: BuiltValueNullFieldError.checkNotNull(
                text, r'IngredientMatchOut', 'text'),
            ingredient: _ingredient?.build(),
            confidence: confidence,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ingredient';
        _ingredient?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientMatchOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
