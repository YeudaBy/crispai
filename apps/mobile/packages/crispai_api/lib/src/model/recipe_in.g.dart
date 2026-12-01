// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecipeInLanguageEnum _$recipeInLanguageEnum_en =
    const RecipeInLanguageEnum._('en');
const RecipeInLanguageEnum _$recipeInLanguageEnum_he =
    const RecipeInLanguageEnum._('he');

RecipeInLanguageEnum _$recipeInLanguageEnumValueOf(String name) {
  switch (name) {
    case 'en':
      return _$recipeInLanguageEnum_en;
    case 'he':
      return _$recipeInLanguageEnum_he;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecipeInLanguageEnum> _$recipeInLanguageEnumValues =
    BuiltSet<RecipeInLanguageEnum>(const <RecipeInLanguageEnum>[
  _$recipeInLanguageEnum_en,
  _$recipeInLanguageEnum_he,
]);

Serializer<RecipeInLanguageEnum> _$recipeInLanguageEnumSerializer =
    _$RecipeInLanguageEnumSerializer();

class _$RecipeInLanguageEnumSerializer
    implements PrimitiveSerializer<RecipeInLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'he': 'he',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'he': 'he',
  };

  @override
  final Iterable<Type> types = const <Type>[RecipeInLanguageEnum];
  @override
  final String wireName = 'RecipeInLanguageEnum';

  @override
  Object serialize(Serializers serializers, RecipeInLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecipeInLanguageEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecipeInLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RecipeIn extends RecipeIn {
  @override
  final String title;
  @override
  final String? description;
  @override
  final RecipeInLanguageEnum? language;
  @override
  final String? coverMediaId;
  @override
  final BuiltList<String>? galleryMediaIds;
  @override
  final ServingsIn? servings;
  @override
  final TimesIn? times;
  @override
  final Difficulty? difficulty;
  @override
  final String? cuisineId;
  @override
  final BuiltList<String>? categoryIds;
  @override
  final BuiltList<String>? tags;
  @override
  final BuiltList<String>? dietaryFlags;
  @override
  final BuiltList<IngredientSectionIn>? ingredientSections;
  @override
  final BuiltList<StepSectionIn>? stepSections;
  @override
  final BuiltList<EquipmentIn>? equipment;
  @override
  final String? tips;
  @override
  final BuiltList<String>? links;
  @override
  final SourceIn? source_;
  @override
  final Visibility? visibility;

  factory _$RecipeIn([void Function(RecipeInBuilder)? updates]) =>
      (RecipeInBuilder()..update(updates))._build();

  _$RecipeIn._(
      {required this.title,
      this.description,
      this.language,
      this.coverMediaId,
      this.galleryMediaIds,
      this.servings,
      this.times,
      this.difficulty,
      this.cuisineId,
      this.categoryIds,
      this.tags,
      this.dietaryFlags,
      this.ingredientSections,
      this.stepSections,
      this.equipment,
      this.tips,
      this.links,
      this.source_,
      this.visibility})
      : super._();
  @override
  RecipeIn rebuild(void Function(RecipeInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecipeInBuilder toBuilder() => RecipeInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecipeIn &&
        title == other.title &&
        description == other.description &&
        language == other.language &&
        coverMediaId == other.coverMediaId &&
        galleryMediaIds == other.galleryMediaIds &&
        servings == other.servings &&
        times == other.times &&
        difficulty == other.difficulty &&
        cuisineId == other.cuisineId &&
        categoryIds == other.categoryIds &&
        tags == other.tags &&
        dietaryFlags == other.dietaryFlags &&
        ingredientSections == other.ingredientSections &&
        stepSections == other.stepSections &&
        equipment == other.equipment &&
        tips == other.tips &&
        links == other.links &&
        source_ == other.source_ &&
        visibility == other.visibility;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, coverMediaId.hashCode);
    _$hash = $jc(_$hash, galleryMediaIds.hashCode);
    _$hash = $jc(_$hash, servings.hashCode);
    _$hash = $jc(_$hash, times.hashCode);
    _$hash = $jc(_$hash, difficulty.hashCode);
    _$hash = $jc(_$hash, cuisineId.hashCode);
    _$hash = $jc(_$hash, categoryIds.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jc(_$hash, dietaryFlags.hashCode);
    _$hash = $jc(_$hash, ingredientSections.hashCode);
    _$hash = $jc(_$hash, stepSections.hashCode);
    _$hash = $jc(_$hash, equipment.hashCode);
    _$hash = $jc(_$hash, tips.hashCode);
    _$hash = $jc(_$hash, links.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, visibility.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecipeIn')
          ..add('title', title)
          ..add('description', description)
          ..add('language', language)
          ..add('coverMediaId', coverMediaId)
          ..add('galleryMediaIds', galleryMediaIds)
          ..add('servings', servings)
          ..add('times', times)
          ..add('difficulty', difficulty)
          ..add('cuisineId', cuisineId)
          ..add('categoryIds', categoryIds)
          ..add('tags', tags)
          ..add('dietaryFlags', dietaryFlags)
          ..add('ingredientSections', ingredientSections)
          ..add('stepSections', stepSections)
          ..add('equipment', equipment)
          ..add('tips', tips)
          ..add('links', links)
          ..add('source_', source_)
          ..add('visibility', visibility))
        .toString();
  }
}

class RecipeInBuilder implements Builder<RecipeIn, RecipeInBuilder> {
  _$RecipeIn? _$v;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  RecipeInLanguageEnum? _language;
  RecipeInLanguageEnum? get language => _$this._language;
  set language(RecipeInLanguageEnum? language) => _$this._language = language;

  String? _coverMediaId;
  String? get coverMediaId => _$this._coverMediaId;
  set coverMediaId(String? coverMediaId) => _$this._coverMediaId = coverMediaId;

  ListBuilder<String>? _galleryMediaIds;
  ListBuilder<String> get galleryMediaIds =>
      _$this._galleryMediaIds ??= ListBuilder<String>();
  set galleryMediaIds(ListBuilder<String>? galleryMediaIds) =>
      _$this._galleryMediaIds = galleryMediaIds;

  ServingsInBuilder? _servings;
  ServingsInBuilder get servings => _$this._servings ??= ServingsInBuilder();
  set servings(ServingsInBuilder? servings) => _$this._servings = servings;

  TimesInBuilder? _times;
  TimesInBuilder get times => _$this._times ??= TimesInBuilder();
  set times(TimesInBuilder? times) => _$this._times = times;

  Difficulty? _difficulty;
  Difficulty? get difficulty => _$this._difficulty;
  set difficulty(Difficulty? difficulty) => _$this._difficulty = difficulty;

  String? _cuisineId;
  String? get cuisineId => _$this._cuisineId;
  set cuisineId(String? cuisineId) => _$this._cuisineId = cuisineId;

  ListBuilder<String>? _categoryIds;
  ListBuilder<String> get categoryIds =>
      _$this._categoryIds ??= ListBuilder<String>();
  set categoryIds(ListBuilder<String>? categoryIds) =>
      _$this._categoryIds = categoryIds;

  ListBuilder<String>? _tags;
  ListBuilder<String> get tags => _$this._tags ??= ListBuilder<String>();
  set tags(ListBuilder<String>? tags) => _$this._tags = tags;

  ListBuilder<String>? _dietaryFlags;
  ListBuilder<String> get dietaryFlags =>
      _$this._dietaryFlags ??= ListBuilder<String>();
  set dietaryFlags(ListBuilder<String>? dietaryFlags) =>
      _$this._dietaryFlags = dietaryFlags;

  ListBuilder<IngredientSectionIn>? _ingredientSections;
  ListBuilder<IngredientSectionIn> get ingredientSections =>
      _$this._ingredientSections ??= ListBuilder<IngredientSectionIn>();
  set ingredientSections(
          ListBuilder<IngredientSectionIn>? ingredientSections) =>
      _$this._ingredientSections = ingredientSections;

  ListBuilder<StepSectionIn>? _stepSections;
  ListBuilder<StepSectionIn> get stepSections =>
      _$this._stepSections ??= ListBuilder<StepSectionIn>();
  set stepSections(ListBuilder<StepSectionIn>? stepSections) =>
      _$this._stepSections = stepSections;

  ListBuilder<EquipmentIn>? _equipment;
  ListBuilder<EquipmentIn> get equipment =>
      _$this._equipment ??= ListBuilder<EquipmentIn>();
  set equipment(ListBuilder<EquipmentIn>? equipment) =>
      _$this._equipment = equipment;

  String? _tips;
  String? get tips => _$this._tips;
  set tips(String? tips) => _$this._tips = tips;

  ListBuilder<String>? _links;
  ListBuilder<String> get links => _$this._links ??= ListBuilder<String>();
  set links(ListBuilder<String>? links) => _$this._links = links;

  SourceInBuilder? _source_;
  SourceInBuilder get source_ => _$this._source_ ??= SourceInBuilder();
  set source_(SourceInBuilder? source_) => _$this._source_ = source_;

  Visibility? _visibility;
  Visibility? get visibility => _$this._visibility;
  set visibility(Visibility? visibility) => _$this._visibility = visibility;

  RecipeInBuilder() {
    RecipeIn._defaults(this);
  }

  RecipeInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _description = $v.description;
      _language = $v.language;
      _coverMediaId = $v.coverMediaId;
      _galleryMediaIds = $v.galleryMediaIds?.toBuilder();
      _servings = $v.servings?.toBuilder();
      _times = $v.times?.toBuilder();
      _difficulty = $v.difficulty;
      _cuisineId = $v.cuisineId;
      _categoryIds = $v.categoryIds?.toBuilder();
      _tags = $v.tags?.toBuilder();
      _dietaryFlags = $v.dietaryFlags?.toBuilder();
      _ingredientSections = $v.ingredientSections?.toBuilder();
      _stepSections = $v.stepSections?.toBuilder();
      _equipment = $v.equipment?.toBuilder();
      _tips = $v.tips;
      _links = $v.links?.toBuilder();
      _source_ = $v.source_?.toBuilder();
      _visibility = $v.visibility;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecipeIn other) {
    _$v = other as _$RecipeIn;
  }

  @override
  void update(void Function(RecipeInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecipeIn build() => _build();

  _$RecipeIn _build() {
    _$RecipeIn _$result;
    try {
      _$result = _$v ??
          _$RecipeIn._(
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'RecipeIn', 'title'),
            description: description,
            language: language,
            coverMediaId: coverMediaId,
            galleryMediaIds: _galleryMediaIds?.build(),
            servings: _servings?.build(),
            times: _times?.build(),
            difficulty: difficulty,
            cuisineId: cuisineId,
            categoryIds: _categoryIds?.build(),
            tags: _tags?.build(),
            dietaryFlags: _dietaryFlags?.build(),
            ingredientSections: _ingredientSections?.build(),
            stepSections: _stepSections?.build(),
            equipment: _equipment?.build(),
            tips: tips,
            links: _links?.build(),
            source_: _source_?.build(),
            visibility: visibility,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'galleryMediaIds';
        _galleryMediaIds?.build();
        _$failedField = 'servings';
        _servings?.build();
        _$failedField = 'times';
        _times?.build();

        _$failedField = 'categoryIds';
        _categoryIds?.build();
        _$failedField = 'tags';
        _tags?.build();
        _$failedField = 'dietaryFlags';
        _dietaryFlags?.build();
        _$failedField = 'ingredientSections';
        _ingredientSections?.build();
        _$failedField = 'stepSections';
        _stepSections?.build();
        _$failedField = 'equipment';
        _equipment?.build();

        _$failedField = 'links';
        _links?.build();
        _$failedField = 'source_';
        _source_?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecipeIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
