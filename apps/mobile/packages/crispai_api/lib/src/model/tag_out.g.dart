// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TagOut extends TagOut {
  @override
  final String slug;
  @override
  final String name;
  @override
  final int usageCount;

  factory _$TagOut([void Function(TagOutBuilder)? updates]) =>
      (TagOutBuilder()..update(updates))._build();

  _$TagOut._({required this.slug, required this.name, required this.usageCount})
      : super._();
  @override
  TagOut rebuild(void Function(TagOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TagOutBuilder toBuilder() => TagOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TagOut &&
        slug == other.slug &&
        name == other.name &&
        usageCount == other.usageCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, usageCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TagOut')
          ..add('slug', slug)
          ..add('name', name)
          ..add('usageCount', usageCount))
        .toString();
  }
}

class TagOutBuilder implements Builder<TagOut, TagOutBuilder> {
  _$TagOut? _$v;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _usageCount;
  int? get usageCount => _$this._usageCount;
  set usageCount(int? usageCount) => _$this._usageCount = usageCount;

  TagOutBuilder() {
    TagOut._defaults(this);
  }

  TagOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _slug = $v.slug;
      _name = $v.name;
      _usageCount = $v.usageCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TagOut other) {
    _$v = other as _$TagOut;
  }

  @override
  void update(void Function(TagOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TagOut build() => _build();

  _$TagOut _build() {
    final _$result = _$v ??
        _$TagOut._(
          slug: BuiltValueNullFieldError.checkNotNull(slug, r'TagOut', 'slug'),
          name: BuiltValueNullFieldError.checkNotNull(name, r'TagOut', 'name'),
          usageCount: BuiltValueNullFieldError.checkNotNull(
              usageCount, r'TagOut', 'usageCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
