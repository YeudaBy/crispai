// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientDetail extends IngredientDetail {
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
  @override
  final IngredientRef? parent;
  @override
  final BuiltList<IngredientRef> children;
  @override
  final BuiltList<String> aliases;
  @override
  final BuiltList<AllergenOut> allergens;
  @override
  final String? defaultUnitCode;

  factory _$IngredientDetail(
          [void Function(IngredientDetailBuilder)? updates]) =>
      (IngredientDetailBuilder()..update(updates))._build();

  _$IngredientDetail._(
      {required this.id,
      required this.slug,
      required this.name,
      this.namePlural,
      this.category,
      this.imageUrl,
      this.pending,
      this.parent,
      required this.children,
      required this.aliases,
      required this.allergens,
      this.defaultUnitCode})
      : super._();
  @override
  IngredientDetail rebuild(void Function(IngredientDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientDetailBuilder toBuilder() =>
      IngredientDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientDetail &&
        id == other.id &&
        slug == other.slug &&
        name == other.name &&
        namePlural == other.namePlural &&
        category == other.category &&
        imageUrl == other.imageUrl &&
        pending == other.pending &&
        parent == other.parent &&
        children == other.children &&
        aliases == other.aliases &&
        allergens == other.allergens &&
        defaultUnitCode == other.defaultUnitCode;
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
    _$hash = $jc(_$hash, parent.hashCode);
    _$hash = $jc(_$hash, children.hashCode);
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jc(_$hash, allergens.hashCode);
    _$hash = $jc(_$hash, defaultUnitCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientDetail')
          ..add('id', id)
          ..add('slug', slug)
          ..add('name', name)
          ..add('namePlural', namePlural)
          ..add('category', category)
          ..add('imageUrl', imageUrl)
          ..add('pending', pending)
          ..add('parent', parent)
          ..add('children', children)
          ..add('aliases', aliases)
          ..add('allergens', allergens)
          ..add('defaultUnitCode', defaultUnitCode))
        .toString();
  }
}

class IngredientDetailBuilder
    implements Builder<IngredientDetail, IngredientDetailBuilder> {
  _$IngredientDetail? _$v;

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

  IngredientRefBuilder? _parent;
  IngredientRefBuilder get parent => _$this._parent ??= IngredientRefBuilder();
  set parent(IngredientRefBuilder? parent) => _$this._parent = parent;

  ListBuilder<IngredientRef>? _children;
  ListBuilder<IngredientRef> get children =>
      _$this._children ??= ListBuilder<IngredientRef>();
  set children(ListBuilder<IngredientRef>? children) =>
      _$this._children = children;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  ListBuilder<AllergenOut>? _allergens;
  ListBuilder<AllergenOut> get allergens =>
      _$this._allergens ??= ListBuilder<AllergenOut>();
  set allergens(ListBuilder<AllergenOut>? allergens) =>
      _$this._allergens = allergens;

  String? _defaultUnitCode;
  String? get defaultUnitCode => _$this._defaultUnitCode;
  set defaultUnitCode(String? defaultUnitCode) =>
      _$this._defaultUnitCode = defaultUnitCode;

  IngredientDetailBuilder() {
    IngredientDetail._defaults(this);
  }

  IngredientDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slug = $v.slug;
      _name = $v.name;
      _namePlural = $v.namePlural;
      _category = $v.category;
      _imageUrl = $v.imageUrl;
      _pending = $v.pending;
      _parent = $v.parent?.toBuilder();
      _children = $v.children.toBuilder();
      _aliases = $v.aliases.toBuilder();
      _allergens = $v.allergens.toBuilder();
      _defaultUnitCode = $v.defaultUnitCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientDetail other) {
    _$v = other as _$IngredientDetail;
  }

  @override
  void update(void Function(IngredientDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientDetail build() => _build();

  _$IngredientDetail _build() {
    _$IngredientDetail _$result;
    try {
      _$result = _$v ??
          _$IngredientDetail._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'IngredientDetail', 'id'),
            slug: BuiltValueNullFieldError.checkNotNull(
                slug, r'IngredientDetail', 'slug'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'IngredientDetail', 'name'),
            namePlural: namePlural,
            category: category,
            imageUrl: imageUrl,
            pending: pending,
            parent: _parent?.build(),
            children: children.build(),
            aliases: aliases.build(),
            allergens: allergens.build(),
            defaultUnitCode: defaultUnitCode,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'parent';
        _parent?.build();
        _$failedField = 'children';
        children.build();
        _$failedField = 'aliases';
        aliases.build();
        _$failedField = 'allergens';
        allergens.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
