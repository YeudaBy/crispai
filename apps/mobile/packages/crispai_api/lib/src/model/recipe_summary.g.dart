// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecipeSummary extends RecipeSummary {
  @override
  final String id;
  @override
  final String slug;
  @override
  final String title;
  @override
  final String? description;
  @override
  final MediaRef? cover;
  @override
  final int? totalMinutes;
  @override
  final Difficulty? difficulty;
  @override
  final RecipeStatus status;
  @override
  final Visibility visibility;
  @override
  final UserSummary author;
  @override
  final Stats stats;
  @override
  final FoodFacts? food;
  @override
  final DateTime? publishedAt;
  @override
  final DateTime updatedAt;

  factory _$RecipeSummary([void Function(RecipeSummaryBuilder)? updates]) =>
      (RecipeSummaryBuilder()..update(updates))._build();

  _$RecipeSummary._(
      {required this.id,
      required this.slug,
      required this.title,
      this.description,
      this.cover,
      this.totalMinutes,
      this.difficulty,
      required this.status,
      required this.visibility,
      required this.author,
      required this.stats,
      this.food,
      this.publishedAt,
      required this.updatedAt})
      : super._();
  @override
  RecipeSummary rebuild(void Function(RecipeSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecipeSummaryBuilder toBuilder() => RecipeSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecipeSummary &&
        id == other.id &&
        slug == other.slug &&
        title == other.title &&
        description == other.description &&
        cover == other.cover &&
        totalMinutes == other.totalMinutes &&
        difficulty == other.difficulty &&
        status == other.status &&
        visibility == other.visibility &&
        author == other.author &&
        stats == other.stats &&
        food == other.food &&
        publishedAt == other.publishedAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, cover.hashCode);
    _$hash = $jc(_$hash, totalMinutes.hashCode);
    _$hash = $jc(_$hash, difficulty.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, visibility.hashCode);
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, stats.hashCode);
    _$hash = $jc(_$hash, food.hashCode);
    _$hash = $jc(_$hash, publishedAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecipeSummary')
          ..add('id', id)
          ..add('slug', slug)
          ..add('title', title)
          ..add('description', description)
          ..add('cover', cover)
          ..add('totalMinutes', totalMinutes)
          ..add('difficulty', difficulty)
          ..add('status', status)
          ..add('visibility', visibility)
          ..add('author', author)
          ..add('stats', stats)
          ..add('food', food)
          ..add('publishedAt', publishedAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class RecipeSummaryBuilder
    implements Builder<RecipeSummary, RecipeSummaryBuilder> {
  _$RecipeSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  MediaRefBuilder? _cover;
  MediaRefBuilder get cover => _$this._cover ??= MediaRefBuilder();
  set cover(MediaRefBuilder? cover) => _$this._cover = cover;

  int? _totalMinutes;
  int? get totalMinutes => _$this._totalMinutes;
  set totalMinutes(int? totalMinutes) => _$this._totalMinutes = totalMinutes;

  Difficulty? _difficulty;
  Difficulty? get difficulty => _$this._difficulty;
  set difficulty(Difficulty? difficulty) => _$this._difficulty = difficulty;

  RecipeStatus? _status;
  RecipeStatus? get status => _$this._status;
  set status(RecipeStatus? status) => _$this._status = status;

  Visibility? _visibility;
  Visibility? get visibility => _$this._visibility;
  set visibility(Visibility? visibility) => _$this._visibility = visibility;

  UserSummaryBuilder? _author;
  UserSummaryBuilder get author => _$this._author ??= UserSummaryBuilder();
  set author(UserSummaryBuilder? author) => _$this._author = author;

  StatsBuilder? _stats;
  StatsBuilder get stats => _$this._stats ??= StatsBuilder();
  set stats(StatsBuilder? stats) => _$this._stats = stats;

  FoodFactsBuilder? _food;
  FoodFactsBuilder get food => _$this._food ??= FoodFactsBuilder();
  set food(FoodFactsBuilder? food) => _$this._food = food;

  DateTime? _publishedAt;
  DateTime? get publishedAt => _$this._publishedAt;
  set publishedAt(DateTime? publishedAt) => _$this._publishedAt = publishedAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  RecipeSummaryBuilder() {
    RecipeSummary._defaults(this);
  }

  RecipeSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slug = $v.slug;
      _title = $v.title;
      _description = $v.description;
      _cover = $v.cover?.toBuilder();
      _totalMinutes = $v.totalMinutes;
      _difficulty = $v.difficulty;
      _status = $v.status;
      _visibility = $v.visibility;
      _author = $v.author.toBuilder();
      _stats = $v.stats.toBuilder();
      _food = $v.food?.toBuilder();
      _publishedAt = $v.publishedAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecipeSummary other) {
    _$v = other as _$RecipeSummary;
  }

  @override
  void update(void Function(RecipeSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecipeSummary build() => _build();

  _$RecipeSummary _build() {
    _$RecipeSummary _$result;
    try {
      _$result = _$v ??
          _$RecipeSummary._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'RecipeSummary', 'id'),
            slug: BuiltValueNullFieldError.checkNotNull(
                slug, r'RecipeSummary', 'slug'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'RecipeSummary', 'title'),
            description: description,
            cover: _cover?.build(),
            totalMinutes: totalMinutes,
            difficulty: difficulty,
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'RecipeSummary', 'status'),
            visibility: BuiltValueNullFieldError.checkNotNull(
                visibility, r'RecipeSummary', 'visibility'),
            author: author.build(),
            stats: stats.build(),
            food: _food?.build(),
            publishedAt: publishedAt,
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'RecipeSummary', 'updatedAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'cover';
        _cover?.build();

        _$failedField = 'author';
        author.build();
        _$failedField = 'stats';
        stats.build();
        _$failedField = 'food';
        _food?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecipeSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
