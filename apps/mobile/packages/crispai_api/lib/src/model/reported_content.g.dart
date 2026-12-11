// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reported_content.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportedContent extends ReportedContent {
  @override
  final ReportTarget type;
  @override
  final String id;
  @override
  final bool available;
  @override
  final String? title;
  @override
  final String? excerpt;
  @override
  final UserSummary? author;
  @override
  final String? recipeId;
  @override
  final String? recipeSlug;
  @override
  final ModerationState? moderationState;

  factory _$ReportedContent([void Function(ReportedContentBuilder)? updates]) =>
      (ReportedContentBuilder()..update(updates))._build();

  _$ReportedContent._(
      {required this.type,
      required this.id,
      required this.available,
      this.title,
      this.excerpt,
      this.author,
      this.recipeId,
      this.recipeSlug,
      this.moderationState})
      : super._();
  @override
  ReportedContent rebuild(void Function(ReportedContentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportedContentBuilder toBuilder() => ReportedContentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportedContent &&
        type == other.type &&
        id == other.id &&
        available == other.available &&
        title == other.title &&
        excerpt == other.excerpt &&
        author == other.author &&
        recipeId == other.recipeId &&
        recipeSlug == other.recipeSlug &&
        moderationState == other.moderationState;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, available.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, excerpt.hashCode);
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jc(_$hash, recipeSlug.hashCode);
    _$hash = $jc(_$hash, moderationState.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportedContent')
          ..add('type', type)
          ..add('id', id)
          ..add('available', available)
          ..add('title', title)
          ..add('excerpt', excerpt)
          ..add('author', author)
          ..add('recipeId', recipeId)
          ..add('recipeSlug', recipeSlug)
          ..add('moderationState', moderationState))
        .toString();
  }
}

class ReportedContentBuilder
    implements Builder<ReportedContent, ReportedContentBuilder> {
  _$ReportedContent? _$v;

  ReportTarget? _type;
  ReportTarget? get type => _$this._type;
  set type(ReportTarget? type) => _$this._type = type;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  bool? _available;
  bool? get available => _$this._available;
  set available(bool? available) => _$this._available = available;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _excerpt;
  String? get excerpt => _$this._excerpt;
  set excerpt(String? excerpt) => _$this._excerpt = excerpt;

  UserSummaryBuilder? _author;
  UserSummaryBuilder get author => _$this._author ??= UserSummaryBuilder();
  set author(UserSummaryBuilder? author) => _$this._author = author;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  String? _recipeSlug;
  String? get recipeSlug => _$this._recipeSlug;
  set recipeSlug(String? recipeSlug) => _$this._recipeSlug = recipeSlug;

  ModerationState? _moderationState;
  ModerationState? get moderationState => _$this._moderationState;
  set moderationState(ModerationState? moderationState) =>
      _$this._moderationState = moderationState;

  ReportedContentBuilder() {
    ReportedContent._defaults(this);
  }

  ReportedContentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _id = $v.id;
      _available = $v.available;
      _title = $v.title;
      _excerpt = $v.excerpt;
      _author = $v.author?.toBuilder();
      _recipeId = $v.recipeId;
      _recipeSlug = $v.recipeSlug;
      _moderationState = $v.moderationState;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportedContent other) {
    _$v = other as _$ReportedContent;
  }

  @override
  void update(void Function(ReportedContentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportedContent build() => _build();

  _$ReportedContent _build() {
    _$ReportedContent _$result;
    try {
      _$result = _$v ??
          _$ReportedContent._(
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ReportedContent', 'type'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ReportedContent', 'id'),
            available: BuiltValueNullFieldError.checkNotNull(
                available, r'ReportedContent', 'available'),
            title: title,
            excerpt: excerpt,
            author: _author?.build(),
            recipeId: recipeId,
            recipeSlug: recipeSlug,
            moderationState: moderationState,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'author';
        _author?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReportedContent', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
