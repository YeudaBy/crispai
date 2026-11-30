// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cuisine_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CuisineOut extends CuisineOut {
  @override
  final String id;
  @override
  final String slug;
  @override
  final String name;

  factory _$CuisineOut([void Function(CuisineOutBuilder)? updates]) =>
      (CuisineOutBuilder()..update(updates))._build();

  _$CuisineOut._({required this.id, required this.slug, required this.name})
      : super._();
  @override
  CuisineOut rebuild(void Function(CuisineOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CuisineOutBuilder toBuilder() => CuisineOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CuisineOut &&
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
    return (newBuiltValueToStringHelper(r'CuisineOut')
          ..add('id', id)
          ..add('slug', slug)
          ..add('name', name))
        .toString();
  }
}

class CuisineOutBuilder implements Builder<CuisineOut, CuisineOutBuilder> {
  _$CuisineOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CuisineOutBuilder() {
    CuisineOut._defaults(this);
  }

  CuisineOutBuilder get _$this {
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
  void replace(CuisineOut other) {
    _$v = other as _$CuisineOut;
  }

  @override
  void update(void Function(CuisineOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CuisineOut build() => _build();

  _$CuisineOut _build() {
    final _$result = _$v ??
        _$CuisineOut._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'CuisineOut', 'id'),
          slug: BuiltValueNullFieldError.checkNotNull(
              slug, r'CuisineOut', 'slug'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CuisineOut', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
