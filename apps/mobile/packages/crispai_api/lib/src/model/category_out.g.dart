// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CategoryOut extends CategoryOut {
  @override
  final String id;
  @override
  final String slug;
  @override
  final String name;

  factory _$CategoryOut([void Function(CategoryOutBuilder)? updates]) =>
      (CategoryOutBuilder()..update(updates))._build();

  _$CategoryOut._({required this.id, required this.slug, required this.name})
      : super._();
  @override
  CategoryOut rebuild(void Function(CategoryOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryOutBuilder toBuilder() => CategoryOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategoryOut &&
        id == other.id &&
        slug == other.slug &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategoryOut')
          ..add('id', id)
          ..add('slug', slug)
          ..add('name', name))
        .toString();
  }
}

class CategoryOutBuilder implements Builder<CategoryOut, CategoryOutBuilder> {
  _$CategoryOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CategoryOutBuilder() {
    CategoryOut._defaults(this);
  }

  CategoryOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slug = $v.slug;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategoryOut other) {
    _$v = other as _$CategoryOut;
  }

  @override
  void update(void Function(CategoryOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategoryOut build() => _build();

  _$CategoryOut _build() {
    final _$result = _$v ??
        _$CategoryOut._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'CategoryOut', 'id'),
          slug: BuiltValueNullFieldError.checkNotNull(
              slug, r'CategoryOut', 'slug'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CategoryOut', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
