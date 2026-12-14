// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_category_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientCategoryOut extends IngredientCategoryOut {
  @override
  final String code;
  @override
  final String name;
  @override
  final String? imageUrl;

  factory _$IngredientCategoryOut(
          [void Function(IngredientCategoryOutBuilder)? updates]) =>
      (IngredientCategoryOutBuilder()..update(updates))._build();

  _$IngredientCategoryOut._(
      {required this.code, required this.name, this.imageUrl})
      : super._();
  @override
  IngredientCategoryOut rebuild(
          void Function(IngredientCategoryOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientCategoryOutBuilder toBuilder() =>
      IngredientCategoryOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientCategoryOut &&
        code == other.code &&
        name == other.name &&
        imageUrl == other.imageUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, imageUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientCategoryOut')
          ..add('code', code)
          ..add('name', name)
          ..add('imageUrl', imageUrl))
        .toString();
  }
}

class IngredientCategoryOutBuilder
    implements Builder<IngredientCategoryOut, IngredientCategoryOutBuilder> {
  _$IngredientCategoryOut? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _imageUrl;
  String? get imageUrl => _$this._imageUrl;
  set imageUrl(String? imageUrl) => _$this._imageUrl = imageUrl;

  IngredientCategoryOutBuilder() {
    IngredientCategoryOut._defaults(this);
  }

  IngredientCategoryOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _name = $v.name;
      _imageUrl = $v.imageUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientCategoryOut other) {
    _$v = other as _$IngredientCategoryOut;
  }

  @override
  void update(void Function(IngredientCategoryOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientCategoryOut build() => _build();

  _$IngredientCategoryOut _build() {
    final _$result = _$v ??
        _$IngredientCategoryOut._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'IngredientCategoryOut', 'code'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'IngredientCategoryOut', 'name'),
          imageUrl: imageUrl,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
