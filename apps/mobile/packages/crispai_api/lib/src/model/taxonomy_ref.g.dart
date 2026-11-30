// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'taxonomy_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TaxonomyRef extends TaxonomyRef {
  @override
  final String id;
  @override
  final String slug;
  @override
  final String name;

  factory _$TaxonomyRef([void Function(TaxonomyRefBuilder)? updates]) =>
      (TaxonomyRefBuilder()..update(updates))._build();

  _$TaxonomyRef._({required this.id, required this.slug, required this.name})
      : super._();
  @override
  TaxonomyRef rebuild(void Function(TaxonomyRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TaxonomyRefBuilder toBuilder() => TaxonomyRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TaxonomyRef &&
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
    return (newBuiltValueToStringHelper(r'TaxonomyRef')
          ..add('id', id)
          ..add('slug', slug)
          ..add('name', name))
        .toString();
  }
}

class TaxonomyRefBuilder implements Builder<TaxonomyRef, TaxonomyRefBuilder> {
  _$TaxonomyRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  TaxonomyRefBuilder() {
    TaxonomyRef._defaults(this);
  }

  TaxonomyRefBuilder get _$this {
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
  void replace(TaxonomyRef other) {
    _$v = other as _$TaxonomyRef;
  }

  @override
  void update(void Function(TaxonomyRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TaxonomyRef build() => _build();

  _$TaxonomyRef _build() {
    final _$result = _$v ??
        _$TaxonomyRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'TaxonomyRef', 'id'),
          slug: BuiltValueNullFieldError.checkNotNull(
              slug, r'TaxonomyRef', 'slug'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'TaxonomyRef', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
