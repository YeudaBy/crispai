// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CommentOut extends CommentOut {
  @override
  final String id;
  @override
  final String recipeId;
  @override
  final String? parentId;
  @override
  final UserSummary author;
  @override
  final String body;
  @override
  final bool isPinned;
  @override
  final bool isRecipeAuthor;
  @override
  final bool canEdit;
  @override
  final bool canDelete;
  @override
  final DateTime? editedAt;
  @override
  final DateTime createdAt;
  @override
  final ReactionSummary? reactions;
  @override
  final BuiltList<CommentOut>? replies;

  factory _$CommentOut([void Function(CommentOutBuilder)? updates]) =>
      (CommentOutBuilder()..update(updates))._build();

  _$CommentOut._(
      {required this.id,
      required this.recipeId,
      this.parentId,
      required this.author,
      required this.body,
      required this.isPinned,
      required this.isRecipeAuthor,
      required this.canEdit,
      required this.canDelete,
      this.editedAt,
      required this.createdAt,
      this.reactions,
      this.replies})
      : super._();
  @override
  CommentOut rebuild(void Function(CommentOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CommentOutBuilder toBuilder() => CommentOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CommentOut &&
        id == other.id &&
        recipeId == other.recipeId &&
        parentId == other.parentId &&
        author == other.author &&
        body == other.body &&
        isPinned == other.isPinned &&
        isRecipeAuthor == other.isRecipeAuthor &&
        canEdit == other.canEdit &&
        canDelete == other.canDelete &&
        editedAt == other.editedAt &&
        createdAt == other.createdAt &&
        reactions == other.reactions &&
        replies == other.replies;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, isPinned.hashCode);
    _$hash = $jc(_$hash, isRecipeAuthor.hashCode);
    _$hash = $jc(_$hash, canEdit.hashCode);
    _$hash = $jc(_$hash, canDelete.hashCode);
    _$hash = $jc(_$hash, editedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, reactions.hashCode);
    _$hash = $jc(_$hash, replies.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CommentOut')
          ..add('id', id)
          ..add('recipeId', recipeId)
          ..add('parentId', parentId)
          ..add('author', author)
          ..add('body', body)
          ..add('isPinned', isPinned)
          ..add('isRecipeAuthor', isRecipeAuthor)
          ..add('canEdit', canEdit)
          ..add('canDelete', canDelete)
          ..add('editedAt', editedAt)
          ..add('createdAt', createdAt)
          ..add('reactions', reactions)
          ..add('replies', replies))
        .toString();
  }
}

class CommentOutBuilder implements Builder<CommentOut, CommentOutBuilder> {
  _$CommentOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  UserSummaryBuilder? _author;
  UserSummaryBuilder get author => _$this._author ??= UserSummaryBuilder();
  set author(UserSummaryBuilder? author) => _$this._author = author;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  bool? _isPinned;
  bool? get isPinned => _$this._isPinned;
  set isPinned(bool? isPinned) => _$this._isPinned = isPinned;

  bool? _isRecipeAuthor;
  bool? get isRecipeAuthor => _$this._isRecipeAuthor;
  set isRecipeAuthor(bool? isRecipeAuthor) =>
      _$this._isRecipeAuthor = isRecipeAuthor;

  bool? _canEdit;
  bool? get canEdit => _$this._canEdit;
  set canEdit(bool? canEdit) => _$this._canEdit = canEdit;

  bool? _canDelete;
  bool? get canDelete => _$this._canDelete;
  set canDelete(bool? canDelete) => _$this._canDelete = canDelete;

  DateTime? _editedAt;
  DateTime? get editedAt => _$this._editedAt;
  set editedAt(DateTime? editedAt) => _$this._editedAt = editedAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ReactionSummaryBuilder? _reactions;
  ReactionSummaryBuilder get reactions =>
      _$this._reactions ??= ReactionSummaryBuilder();
  set reactions(ReactionSummaryBuilder? reactions) =>
      _$this._reactions = reactions;

  ListBuilder<CommentOut>? _replies;
  ListBuilder<CommentOut> get replies =>
      _$this._replies ??= ListBuilder<CommentOut>();
  set replies(ListBuilder<CommentOut>? replies) => _$this._replies = replies;

  CommentOutBuilder() {
    CommentOut._defaults(this);
  }

  CommentOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _recipeId = $v.recipeId;
      _parentId = $v.parentId;
      _author = $v.author.toBuilder();
      _body = $v.body;
      _isPinned = $v.isPinned;
      _isRecipeAuthor = $v.isRecipeAuthor;
      _canEdit = $v.canEdit;
      _canDelete = $v.canDelete;
      _editedAt = $v.editedAt;
      _createdAt = $v.createdAt;
      _reactions = $v.reactions?.toBuilder();
      _replies = $v.replies?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CommentOut other) {
    _$v = other as _$CommentOut;
  }

  @override
  void update(void Function(CommentOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CommentOut build() => _build();

  _$CommentOut _build() {
    _$CommentOut _$result;
    try {
      _$result = _$v ??
          _$CommentOut._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'CommentOut', 'id'),
            recipeId: BuiltValueNullFieldError.checkNotNull(
                recipeId, r'CommentOut', 'recipeId'),
            parentId: parentId,
            author: author.build(),
            body: BuiltValueNullFieldError.checkNotNull(
                body, r'CommentOut', 'body'),
            isPinned: BuiltValueNullFieldError.checkNotNull(
                isPinned, r'CommentOut', 'isPinned'),
            isRecipeAuthor: BuiltValueNullFieldError.checkNotNull(
                isRecipeAuthor, r'CommentOut', 'isRecipeAuthor'),
            canEdit: BuiltValueNullFieldError.checkNotNull(
                canEdit, r'CommentOut', 'canEdit'),
            canDelete: BuiltValueNullFieldError.checkNotNull(
                canDelete, r'CommentOut', 'canDelete'),
            editedAt: editedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'CommentOut', 'createdAt'),
            reactions: _reactions?.build(),
            replies: _replies?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'author';
        author.build();

        _$failedField = 'reactions';
        _reactions?.build();
        _$failedField = 'replies';
        _replies?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CommentOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
