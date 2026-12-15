// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ActivityItem extends ActivityItem {
  @override
  final String id;
  @override
  final ActivityKind kind;
  @override
  final UserSummary? actor;
  @override
  final ActivityRecipe recipe;
  @override
  final MediaRef? photo;
  @override
  final String? text;
  @override
  final String targetId;
  @override
  final ReactionSummary? reactions;
  @override
  final DateTime createdAt;

  factory _$ActivityItem([void Function(ActivityItemBuilder)? updates]) =>
      (ActivityItemBuilder()..update(updates))._build();

  _$ActivityItem._(
      {required this.id,
      required this.kind,
      this.actor,
      required this.recipe,
      this.photo,
      this.text,
      required this.targetId,
      this.reactions,
      required this.createdAt})
      : super._();
  @override
  ActivityItem rebuild(void Function(ActivityItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ActivityItemBuilder toBuilder() => ActivityItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ActivityItem &&
        id == other.id &&
        kind == other.kind &&
        actor == other.actor &&
        recipe == other.recipe &&
        photo == other.photo &&
        text == other.text &&
        targetId == other.targetId &&
        reactions == other.reactions &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, actor.hashCode);
    _$hash = $jc(_$hash, recipe.hashCode);
    _$hash = $jc(_$hash, photo.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, targetId.hashCode);
    _$hash = $jc(_$hash, reactions.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ActivityItem')
          ..add('id', id)
          ..add('kind', kind)
          ..add('actor', actor)
          ..add('recipe', recipe)
          ..add('photo', photo)
          ..add('text', text)
          ..add('targetId', targetId)
          ..add('reactions', reactions)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class ActivityItemBuilder
    implements Builder<ActivityItem, ActivityItemBuilder> {
  _$ActivityItem? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ActivityKind? _kind;
  ActivityKind? get kind => _$this._kind;
  set kind(ActivityKind? kind) => _$this._kind = kind;

  UserSummaryBuilder? _actor;
  UserSummaryBuilder get actor => _$this._actor ??= UserSummaryBuilder();
  set actor(UserSummaryBuilder? actor) => _$this._actor = actor;

  ActivityRecipeBuilder? _recipe;
  ActivityRecipeBuilder get recipe =>
      _$this._recipe ??= ActivityRecipeBuilder();
  set recipe(ActivityRecipeBuilder? recipe) => _$this._recipe = recipe;

  MediaRefBuilder? _photo;
  MediaRefBuilder get photo => _$this._photo ??= MediaRefBuilder();
  set photo(MediaRefBuilder? photo) => _$this._photo = photo;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  String? _targetId;
  String? get targetId => _$this._targetId;
  set targetId(String? targetId) => _$this._targetId = targetId;

  ReactionSummaryBuilder? _reactions;
  ReactionSummaryBuilder get reactions =>
      _$this._reactions ??= ReactionSummaryBuilder();
  set reactions(ReactionSummaryBuilder? reactions) =>
      _$this._reactions = reactions;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ActivityItemBuilder() {
    ActivityItem._defaults(this);
  }

  ActivityItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _actor = $v.actor?.toBuilder();
      _recipe = $v.recipe.toBuilder();
      _photo = $v.photo?.toBuilder();
      _text = $v.text;
      _targetId = $v.targetId;
      _reactions = $v.reactions?.toBuilder();
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ActivityItem other) {
    _$v = other as _$ActivityItem;
  }

  @override
  void update(void Function(ActivityItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ActivityItem build() => _build();

  _$ActivityItem _build() {
    _$ActivityItem _$result;
    try {
      _$result = _$v ??
          _$ActivityItem._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ActivityItem', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'ActivityItem', 'kind'),
            actor: _actor?.build(),
            recipe: recipe.build(),
            photo: _photo?.build(),
            text: text,
            targetId: BuiltValueNullFieldError.checkNotNull(
                targetId, r'ActivityItem', 'targetId'),
            reactions: _reactions?.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'ActivityItem', 'createdAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'actor';
        _actor?.build();
        _$failedField = 'recipe';
        recipe.build();
        _$failedField = 'photo';
        _photo?.build();

        _$failedField = 'reactions';
        _reactions?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ActivityItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
