// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_ingredient_suggestion.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminIngredientSuggestion extends AdminIngredientSuggestion {
  @override
  final String id;
  @override
  final String slug;
  @override
  final BuiltMap<String, String> names;
  @override
  final String? category;
  @override
  final SuggestionStatus status;
  @override
  final DateTime createdAt;
  @override
  final UserSummary? createdBy;
  @override
  final int lines;
  @override
  final BuiltList<IngredientRef> similar;

  factory _$AdminIngredientSuggestion(
          [void Function(AdminIngredientSuggestionBuilder)? updates]) =>
      (AdminIngredientSuggestionBuilder()..update(updates))._build();

  _$AdminIngredientSuggestion._(
      {required this.id,
      required this.slug,
      required this.names,
      this.category,
      required this.status,
      required this.createdAt,
      this.createdBy,
      required this.lines,
      required this.similar})
      : super._();
  @override
  AdminIngredientSuggestion rebuild(
          void Function(AdminIngredientSuggestionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminIngredientSuggestionBuilder toBuilder() =>
      AdminIngredientSuggestionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminIngredientSuggestion &&
        id == other.id &&
        slug == other.slug &&
        names == other.names &&
        category == other.category &&
        status == other.status &&
        createdAt == other.createdAt &&
        createdBy == other.createdBy &&
        lines == other.lines &&
        similar == other.similar;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, names.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, createdBy.hashCode);
    _$hash = $jc(_$hash, lines.hashCode);
    _$hash = $jc(_$hash, similar.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminIngredientSuggestion')
          ..add('id', id)
          ..add('slug', slug)
          ..add('names', names)
          ..add('category', category)
          ..add('status', status)
          ..add('createdAt', createdAt)
          ..add('createdBy', createdBy)
          ..add('lines', lines)
          ..add('similar', similar))
        .toString();
  }
}

class AdminIngredientSuggestionBuilder
    implements
        Builder<AdminIngredientSuggestion, AdminIngredientSuggestionBuilder> {
  _$AdminIngredientSuggestion? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  MapBuilder<String, String>? _names;
  MapBuilder<String, String> get names =>
      _$this._names ??= MapBuilder<String, String>();
  set names(MapBuilder<String, String>? names) => _$this._names = names;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  SuggestionStatus? _status;
  SuggestionStatus? get status => _$this._status;
  set status(SuggestionStatus? status) => _$this._status = status;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  UserSummaryBuilder? _createdBy;
  UserSummaryBuilder get createdBy =>
      _$this._createdBy ??= UserSummaryBuilder();
  set createdBy(UserSummaryBuilder? createdBy) => _$this._createdBy = createdBy;

  int? _lines;
  int? get lines => _$this._lines;
  set lines(int? lines) => _$this._lines = lines;

  ListBuilder<IngredientRef>? _similar;
  ListBuilder<IngredientRef> get similar =>
      _$this._similar ??= ListBuilder<IngredientRef>();
  set similar(ListBuilder<IngredientRef>? similar) => _$this._similar = similar;

  AdminIngredientSuggestionBuilder() {
    AdminIngredientSuggestion._defaults(this);
  }

  AdminIngredientSuggestionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slug = $v.slug;
      _names = $v.names.toBuilder();
      _category = $v.category;
      _status = $v.status;
      _createdAt = $v.createdAt;
      _createdBy = $v.createdBy?.toBuilder();
      _lines = $v.lines;
      _similar = $v.similar.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminIngredientSuggestion other) {
    _$v = other as _$AdminIngredientSuggestion;
  }

  @override
  void update(void Function(AdminIngredientSuggestionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminIngredientSuggestion build() => _build();

  _$AdminIngredientSuggestion _build() {
    _$AdminIngredientSuggestion _$result;
    try {
      _$result = _$v ??
          _$AdminIngredientSuggestion._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AdminIngredientSuggestion', 'id'),
            slug: BuiltValueNullFieldError.checkNotNull(
                slug, r'AdminIngredientSuggestion', 'slug'),
            names: names.build(),
            category: category,
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'AdminIngredientSuggestion', 'status'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AdminIngredientSuggestion', 'createdAt'),
            createdBy: _createdBy?.build(),
            lines: BuiltValueNullFieldError.checkNotNull(
                lines, r'AdminIngredientSuggestion', 'lines'),
            similar: similar.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'names';
        names.build();

        _$failedField = 'createdBy';
        _createdBy?.build();

        _$failedField = 'similar';
        similar.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminIngredientSuggestion', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
