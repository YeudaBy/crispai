// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientRef extends IngredientRef {
  @override
  final String id;
  @override
  final String slug;
  @override
  final String name;
  @override
  final String? namePlural;
  @override
  final String? category;
  @override
  final String? imageUrl;
  @override
  final bool? pending;

  factory _$IngredientRef([void Function(IngredientRefBuilder)? updates]) =>
      (IngredientRefBuilder()..update(updates))._build();

  _$IngredientRef._(
      {required this.id,
      required this.slug,
      required this.name,
      this.namePlural,
      this.category,
      this.imageUrl,
      this.pending})
      : super._();
  @override
  IngredientRef rebuild(void Function(IngredientRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientRefBuilder toBuilder() => IngredientRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientRef &&
        id == other.id &&
        slug == other.slug &&
        name == other.name &&
        namePlural == other.namePlural &&
        category == other.category &&
        imageUrl == other.imageUrl &&
        pending == other.pending;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, namePlural.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, imageUrl.hashCode);
    _$hash = $jc(_$hash, pending.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientRef')
          ..add('id', id)
          ..add('slug', slug)
          ..add('name', name)
          ..add('namePlural', namePlural)
          ..add('category', category)
          ..add('imageUrl', imageUrl)
          ..add('pending', pending))
        .toString();
  }
}

class IngredientRefBuilder
    implements Builder<IngredientRef, IngredientRefBuilder> {
  _$IngredientRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _namePlural;
  String? get namePlural => _$this._namePlural;
  set namePlural(String? namePlural) => _$this._namePlural = namePlural;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  String? _imageUrl;
  String? get imageUrl => _$this._imageUrl;
  set imageUrl(String? imageUrl) => _$this._imageUrl = imageUrl;

  bool? _pending;
  bool? get pending => _$this._pending;
  set pending(bool? pending) => _$this._pending = pending;

  IngredientRefBuilder() {
    IngredientRef._defaults(this);
  }

  IngredientRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slug = $v.slug;
      _name = $v.name;
      _namePlural = $v.namePlural;
      _category = $v.category;
      _imageUrl = $v.imageUrl;
      _pending = $v.pending;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientRef other) {
    _$v = other as _$IngredientRef;
  }

  @override
  void update(void Function(IngredientRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientRef build() => _build();

  _$IngredientRef _build() {
    final _$result = _$v ??
        _$IngredientRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'IngredientRef', 'id'),
          slug: BuiltValueNullFieldError.checkNotNull(
              slug, r'IngredientRef', 'slug'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'IngredientRef', 'name'),
          namePlural: namePlural,
          category: category,
          imageUrl: imageUrl,
          pending: pending,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
