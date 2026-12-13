// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_recipe.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ActivityRecipe extends ActivityRecipe {
  @override
  final String id;
  @override
  final String slug;
  @override
  final String title;
  @override
  final String language;
  @override
  final MediaRef? cover;
  @override
  final UserSummary author;

  factory _$ActivityRecipe([void Function(ActivityRecipeBuilder)? updates]) =>
      (ActivityRecipeBuilder()..update(updates))._build();

  _$ActivityRecipe._(
      {required this.id,
      required this.slug,
      required this.title,
      required this.language,
      this.cover,
      required this.author})
      : super._();
  @override
  ActivityRecipe rebuild(void Function(ActivityRecipeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ActivityRecipeBuilder toBuilder() => ActivityRecipeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ActivityRecipe &&
        id == other.id &&
        slug == other.slug &&
        title == other.title &&
        language == other.language &&
        cover == other.cover &&
        author == other.author;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, cover.hashCode);
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ActivityRecipe')
          ..add('id', id)
          ..add('slug', slug)
          ..add('title', title)
          ..add('language', language)
          ..add('cover', cover)
          ..add('author', author))
        .toString();
  }
}

class ActivityRecipeBuilder
    implements Builder<ActivityRecipe, ActivityRecipeBuilder> {
  _$ActivityRecipe? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _language;
  String? get language => _$this._language;
  set language(String? language) => _$this._language = language;

  MediaRefBuilder? _cover;
  MediaRefBuilder get cover => _$this._cover ??= MediaRefBuilder();
  set cover(MediaRefBuilder? cover) => _$this._cover = cover;

  UserSummaryBuilder? _author;
  UserSummaryBuilder get author => _$this._author ??= UserSummaryBuilder();
  set author(UserSummaryBuilder? author) => _$this._author = author;

  ActivityRecipeBuilder() {
    ActivityRecipe._defaults(this);
  }

  ActivityRecipeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slug = $v.slug;
      _title = $v.title;
      _language = $v.language;
      _cover = $v.cover?.toBuilder();
      _author = $v.author.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ActivityRecipe other) {
    _$v = other as _$ActivityRecipe;
  }

  @override
  void update(void Function(ActivityRecipeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ActivityRecipe build() => _build();

  _$ActivityRecipe _build() {
    _$ActivityRecipe _$result;
    try {
      _$result = _$v ??
          _$ActivityRecipe._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ActivityRecipe', 'id'),
            slug: BuiltValueNullFieldError.checkNotNull(
                slug, r'ActivityRecipe', 'slug'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ActivityRecipe', 'title'),
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'ActivityRecipe', 'language'),
            cover: _cover?.build(),
            author: author.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'cover';
        _cover?.build();
        _$failedField = 'author';
        author.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ActivityRecipe', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
