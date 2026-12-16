// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_save_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecipeSaveResult extends RecipeSaveResult {
  @override
  final String id;
  @override
  final int version;
  @override
  final String slug;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String language;
  @override
  final MediaRef? cover;
  @override
  final BuiltList<MediaRef> gallery;
  @override
  final Servings servings;
  @override
  final Times times;
  @override
  final Difficulty? difficulty;
  @override
  final TaxonomyRef? cuisine;
  @override
  final BuiltList<TaxonomyRef> categories;
  @override
  final BuiltList<String> tags;
  @override
  final BuiltList<String> dietaryFlags;
  @override
  final FoodFacts? food;
  @override
  final BuiltList<IngredientSection> ingredientSections;
  @override
  final BuiltList<StepSection> stepSections;
  @override
  final BuiltList<Equipment> equipment;
  @override
  final String? tips;
  @override
  final BuiltList<RecipeLink>? links;
  @override
  final ModelSource source_;
  @override
  final Visibility visibility;
  @override
  final RecipeStatus status;
  @override
  final UserSummary author;
  @override
  final String? forkedFromId;
  @override
  final Stats stats;
  @override
  final ViewerState viewer;
  @override
  final Scaling? scaling;
  @override
  final DateTime? publishedAt;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final BuiltMap<String, String>? idMap;

  factory _$RecipeSaveResult(
          [void Function(RecipeSaveResultBuilder)? updates]) =>
      (RecipeSaveResultBuilder()..update(updates))._build();

  _$RecipeSaveResult._(
      {required this.id,
      required this.version,
      required this.slug,
      required this.title,
      this.description,
      required this.language,
      this.cover,
      required this.gallery,
      required this.servings,
      required this.times,
      this.difficulty,
      this.cuisine,
      required this.categories,
      required this.tags,
      required this.dietaryFlags,
      this.food,
      required this.ingredientSections,
      required this.stepSections,
      required this.equipment,
      this.tips,
      this.links,
      required this.source_,
      required this.visibility,
      required this.status,
      required this.author,
      this.forkedFromId,
      required this.stats,
      required this.viewer,
      this.scaling,
      this.publishedAt,
      required this.createdAt,
      required this.updatedAt,
      this.idMap})
      : super._();
  @override
  RecipeSaveResult rebuild(void Function(RecipeSaveResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecipeSaveResultBuilder toBuilder() =>
      RecipeSaveResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecipeSaveResult &&
        id == other.id &&
        version == other.version &&
        slug == other.slug &&
        title == other.title &&
        description == other.description &&
        language == other.language &&
        cover == other.cover &&
        gallery == other.gallery &&
        servings == other.servings &&
        times == other.times &&
        difficulty == other.difficulty &&
        cuisine == other.cuisine &&
        categories == other.categories &&
        tags == other.tags &&
        dietaryFlags == other.dietaryFlags &&
        food == other.food &&
        ingredientSections == other.ingredientSections &&
        stepSections == other.stepSections &&
        equipment == other.equipment &&
        tips == other.tips &&
        links == other.links &&
        source_ == other.source_ &&
        visibility == other.visibility &&
        status == other.status &&
        author == other.author &&
        forkedFromId == other.forkedFromId &&
        stats == other.stats &&
        viewer == other.viewer &&
        scaling == other.scaling &&
        publishedAt == other.publishedAt &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        idMap == other.idMap;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, cover.hashCode);
    _$hash = $jc(_$hash, gallery.hashCode);
    _$hash = $jc(_$hash, servings.hashCode);
    _$hash = $jc(_$hash, times.hashCode);
    _$hash = $jc(_$hash, difficulty.hashCode);
    _$hash = $jc(_$hash, cuisine.hashCode);
    _$hash = $jc(_$hash, categories.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jc(_$hash, dietaryFlags.hashCode);
    _$hash = $jc(_$hash, food.hashCode);
    _$hash = $jc(_$hash, ingredientSections.hashCode);
    _$hash = $jc(_$hash, stepSections.hashCode);
    _$hash = $jc(_$hash, equipment.hashCode);
    _$hash = $jc(_$hash, tips.hashCode);
    _$hash = $jc(_$hash, links.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, visibility.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, forkedFromId.hashCode);
    _$hash = $jc(_$hash, stats.hashCode);
    _$hash = $jc(_$hash, viewer.hashCode);
    _$hash = $jc(_$hash, scaling.hashCode);
    _$hash = $jc(_$hash, publishedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, idMap.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecipeSaveResult')
          ..add('id', id)
          ..add('version', version)
          ..add('slug', slug)
          ..add('title', title)
          ..add('description', description)
          ..add('language', language)
          ..add('cover', cover)
          ..add('gallery', gallery)
          ..add('servings', servings)
          ..add('times', times)
          ..add('difficulty', difficulty)
          ..add('cuisine', cuisine)
          ..add('categories', categories)
          ..add('tags', tags)
          ..add('dietaryFlags', dietaryFlags)
          ..add('food', food)
          ..add('ingredientSections', ingredientSections)
          ..add('stepSections', stepSections)
          ..add('equipment', equipment)
          ..add('tips', tips)
          ..add('links', links)
          ..add('source_', source_)
          ..add('visibility', visibility)
          ..add('status', status)
          ..add('author', author)
          ..add('forkedFromId', forkedFromId)
          ..add('stats', stats)
          ..add('viewer', viewer)
          ..add('scaling', scaling)
          ..add('publishedAt', publishedAt)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('idMap', idMap))
        .toString();
  }
}

class RecipeSaveResultBuilder
    implements Builder<RecipeSaveResult, RecipeSaveResultBuilder> {
  _$RecipeSaveResult? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _language;
  String? get language => _$this._language;
  set language(String? language) => _$this._language = language;

  MediaRefBuilder? _cover;
  MediaRefBuilder get cover => _$this._cover ??= MediaRefBuilder();
  set cover(MediaRefBuilder? cover) => _$this._cover = cover;

  ListBuilder<MediaRef>? _gallery;
  ListBuilder<MediaRef> get gallery =>
      _$this._gallery ??= ListBuilder<MediaRef>();
  set gallery(ListBuilder<MediaRef>? gallery) => _$this._gallery = gallery;

  ServingsBuilder? _servings;
  ServingsBuilder get servings => _$this._servings ??= ServingsBuilder();
  set servings(ServingsBuilder? servings) => _$this._servings = servings;

  TimesBuilder? _times;
  TimesBuilder get times => _$this._times ??= TimesBuilder();
  set times(TimesBuilder? times) => _$this._times = times;

  Difficulty? _difficulty;
  Difficulty? get difficulty => _$this._difficulty;
  set difficulty(Difficulty? difficulty) => _$this._difficulty = difficulty;

  TaxonomyRefBuilder? _cuisine;
  TaxonomyRefBuilder get cuisine => _$this._cuisine ??= TaxonomyRefBuilder();
  set cuisine(TaxonomyRefBuilder? cuisine) => _$this._cuisine = cuisine;

  ListBuilder<TaxonomyRef>? _categories;
  ListBuilder<TaxonomyRef> get categories =>
      _$this._categories ??= ListBuilder<TaxonomyRef>();
  set categories(ListBuilder<TaxonomyRef>? categories) =>
      _$this._categories = categories;

  ListBuilder<String>? _tags;
  ListBuilder<String> get tags => _$this._tags ??= ListBuilder<String>();
  set tags(ListBuilder<String>? tags) => _$this._tags = tags;

  ListBuilder<String>? _dietaryFlags;
  ListBuilder<String> get dietaryFlags =>
      _$this._dietaryFlags ??= ListBuilder<String>();
  set dietaryFlags(ListBuilder<String>? dietaryFlags) =>
      _$this._dietaryFlags = dietaryFlags;

  FoodFactsBuilder? _food;
  FoodFactsBuilder get food => _$this._food ??= FoodFactsBuilder();
  set food(FoodFactsBuilder? food) => _$this._food = food;

  ListBuilder<IngredientSection>? _ingredientSections;
  ListBuilder<IngredientSection> get ingredientSections =>
      _$this._ingredientSections ??= ListBuilder<IngredientSection>();
  set ingredientSections(ListBuilder<IngredientSection>? ingredientSections) =>
      _$this._ingredientSections = ingredientSections;

  ListBuilder<StepSection>? _stepSections;
  ListBuilder<StepSection> get stepSections =>
      _$this._stepSections ??= ListBuilder<StepSection>();
  set stepSections(ListBuilder<StepSection>? stepSections) =>
      _$this._stepSections = stepSections;

  ListBuilder<Equipment>? _equipment;
  ListBuilder<Equipment> get equipment =>
      _$this._equipment ??= ListBuilder<Equipment>();
  set equipment(ListBuilder<Equipment>? equipment) =>
      _$this._equipment = equipment;

  String? _tips;
  String? get tips => _$this._tips;
  set tips(String? tips) => _$this._tips = tips;

  ListBuilder<RecipeLink>? _links;
  ListBuilder<RecipeLink> get links =>
      _$this._links ??= ListBuilder<RecipeLink>();
  set links(ListBuilder<RecipeLink>? links) => _$this._links = links;

  ModelSourceBuilder? _source_;
  ModelSourceBuilder get source_ => _$this._source_ ??= ModelSourceBuilder();
  set source_(ModelSourceBuilder? source_) => _$this._source_ = source_;

  Visibility? _visibility;
  Visibility? get visibility => _$this._visibility;
  set visibility(Visibility? visibility) => _$this._visibility = visibility;

  RecipeStatus? _status;
  RecipeStatus? get status => _$this._status;
  set status(RecipeStatus? status) => _$this._status = status;

  UserSummaryBuilder? _author;
  UserSummaryBuilder get author => _$this._author ??= UserSummaryBuilder();
  set author(UserSummaryBuilder? author) => _$this._author = author;

  String? _forkedFromId;
  String? get forkedFromId => _$this._forkedFromId;
  set forkedFromId(String? forkedFromId) => _$this._forkedFromId = forkedFromId;

  StatsBuilder? _stats;
  StatsBuilder get stats => _$this._stats ??= StatsBuilder();
  set stats(StatsBuilder? stats) => _$this._stats = stats;

  ViewerStateBuilder? _viewer;
  ViewerStateBuilder get viewer => _$this._viewer ??= ViewerStateBuilder();
  set viewer(ViewerStateBuilder? viewer) => _$this._viewer = viewer;

  ScalingBuilder? _scaling;
  ScalingBuilder get scaling => _$this._scaling ??= ScalingBuilder();
  set scaling(ScalingBuilder? scaling) => _$this._scaling = scaling;

  DateTime? _publishedAt;
  DateTime? get publishedAt => _$this._publishedAt;
  set publishedAt(DateTime? publishedAt) => _$this._publishedAt = publishedAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  MapBuilder<String, String>? _idMap;
  MapBuilder<String, String> get idMap =>
      _$this._idMap ??= MapBuilder<String, String>();
  set idMap(MapBuilder<String, String>? idMap) => _$this._idMap = idMap;

  RecipeSaveResultBuilder() {
    RecipeSaveResult._defaults(this);
  }

  RecipeSaveResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _version = $v.version;
      _slug = $v.slug;
      _title = $v.title;
      _description = $v.description;
      _language = $v.language;
      _cover = $v.cover?.toBuilder();
      _gallery = $v.gallery.toBuilder();
      _servings = $v.servings.toBuilder();
      _times = $v.times.toBuilder();
      _difficulty = $v.difficulty;
      _cuisine = $v.cuisine?.toBuilder();
      _categories = $v.categories.toBuilder();
      _tags = $v.tags.toBuilder();
      _dietaryFlags = $v.dietaryFlags.toBuilder();
      _food = $v.food?.toBuilder();
      _ingredientSections = $v.ingredientSections.toBuilder();
      _stepSections = $v.stepSections.toBuilder();
      _equipment = $v.equipment.toBuilder();
      _tips = $v.tips;
      _links = $v.links?.toBuilder();
      _source_ = $v.source_.toBuilder();
      _visibility = $v.visibility;
      _status = $v.status;
      _author = $v.author.toBuilder();
      _forkedFromId = $v.forkedFromId;
      _stats = $v.stats.toBuilder();
      _viewer = $v.viewer.toBuilder();
      _scaling = $v.scaling?.toBuilder();
      _publishedAt = $v.publishedAt;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _idMap = $v.idMap?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecipeSaveResult other) {
    _$v = other as _$RecipeSaveResult;
  }

  @override
  void update(void Function(RecipeSaveResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecipeSaveResult build() => _build();

  _$RecipeSaveResult _build() {
    _$RecipeSaveResult _$result;
    try {
      _$result = _$v ??
          _$RecipeSaveResult._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'RecipeSaveResult', 'id'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'RecipeSaveResult', 'version'),
            slug: BuiltValueNullFieldError.checkNotNull(
                slug, r'RecipeSaveResult', 'slug'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'RecipeSaveResult', 'title'),
            description: description,
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'RecipeSaveResult', 'language'),
            cover: _cover?.build(),
            gallery: gallery.build(),
            servings: servings.build(),
            times: times.build(),
            difficulty: difficulty,
            cuisine: _cuisine?.build(),
            categories: categories.build(),
            tags: tags.build(),
            dietaryFlags: dietaryFlags.build(),
            food: _food?.build(),
            ingredientSections: ingredientSections.build(),
            stepSections: stepSections.build(),
            equipment: equipment.build(),
            tips: tips,
            links: _links?.build(),
            source_: source_.build(),
            visibility: BuiltValueNullFieldError.checkNotNull(
                visibility, r'RecipeSaveResult', 'visibility'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'RecipeSaveResult', 'status'),
            author: author.build(),
            forkedFromId: forkedFromId,
            stats: stats.build(),
            viewer: viewer.build(),
            scaling: _scaling?.build(),
            publishedAt: publishedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'RecipeSaveResult', 'createdAt'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'RecipeSaveResult', 'updatedAt'),
            idMap: _idMap?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'cover';
        _cover?.build();
        _$failedField = 'gallery';
        gallery.build();
        _$failedField = 'servings';
        servings.build();
        _$failedField = 'times';
        times.build();

        _$failedField = 'cuisine';
        _cuisine?.build();
        _$failedField = 'categories';
        categories.build();
        _$failedField = 'tags';
        tags.build();
        _$failedField = 'dietaryFlags';
        dietaryFlags.build();
        _$failedField = 'food';
        _food?.build();
        _$failedField = 'ingredientSections';
        ingredientSections.build();
        _$failedField = 'stepSections';
        stepSections.build();
        _$failedField = 'equipment';
        equipment.build();

        _$failedField = 'links';
        _links?.build();
        _$failedField = 'source_';
        source_.build();

        _$failedField = 'author';
        author.build();

        _$failedField = 'stats';
        stats.build();
        _$failedField = 'viewer';
        viewer.build();
        _$failedField = 'scaling';
        _scaling?.build();

        _$failedField = 'idMap';
        _idMap?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecipeSaveResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
