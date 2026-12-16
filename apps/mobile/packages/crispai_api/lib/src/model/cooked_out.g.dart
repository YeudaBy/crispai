// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooked_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CookedOut extends CookedOut {
  @override
  final String id;
  @override
  final String recipeId;
  @override
  final UserSummary user;
  @override
  final String? note;
  @override
  final MediaRef? photo;
  @override
  final BuiltList<MediaRef>? photos;
  @override
  final int? stars;
  @override
  final DateTime createdAt;
  @override
  final ReactionSummary? reactions;

  factory _$CookedOut([void Function(CookedOutBuilder)? updates]) =>
      (CookedOutBuilder()..update(updates))._build();

  _$CookedOut._(
      {required this.id,
      required this.recipeId,
      required this.user,
      this.note,
      this.photo,
      this.photos,
      this.stars,
      required this.createdAt,
      this.reactions})
      : super._();
  @override
  CookedOut rebuild(void Function(CookedOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CookedOutBuilder toBuilder() => CookedOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CookedOut &&
        id == other.id &&
        recipeId == other.recipeId &&
        user == other.user &&
        note == other.note &&
        photo == other.photo &&
        photos == other.photos &&
        stars == other.stars &&
        createdAt == other.createdAt &&
        reactions == other.reactions;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, recipeId.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, photo.hashCode);
    _$hash = $jc(_$hash, photos.hashCode);
    _$hash = $jc(_$hash, stars.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, reactions.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CookedOut')
          ..add('id', id)
          ..add('recipeId', recipeId)
          ..add('user', user)
          ..add('note', note)
          ..add('photo', photo)
          ..add('photos', photos)
          ..add('stars', stars)
          ..add('createdAt', createdAt)
          ..add('reactions', reactions))
        .toString();
  }
}

class CookedOutBuilder implements Builder<CookedOut, CookedOutBuilder> {
  _$CookedOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _recipeId;
  String? get recipeId => _$this._recipeId;
  set recipeId(String? recipeId) => _$this._recipeId = recipeId;

  UserSummaryBuilder? _user;
  UserSummaryBuilder get user => _$this._user ??= UserSummaryBuilder();
  set user(UserSummaryBuilder? user) => _$this._user = user;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  MediaRefBuilder? _photo;
  MediaRefBuilder get photo => _$this._photo ??= MediaRefBuilder();
  set photo(MediaRefBuilder? photo) => _$this._photo = photo;

  ListBuilder<MediaRef>? _photos;
  ListBuilder<MediaRef> get photos =>
      _$this._photos ??= ListBuilder<MediaRef>();
  set photos(ListBuilder<MediaRef>? photos) => _$this._photos = photos;

  int? _stars;
  int? get stars => _$this._stars;
  set stars(int? stars) => _$this._stars = stars;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ReactionSummaryBuilder? _reactions;
  ReactionSummaryBuilder get reactions =>
      _$this._reactions ??= ReactionSummaryBuilder();
  set reactions(ReactionSummaryBuilder? reactions) =>
      _$this._reactions = reactions;

  CookedOutBuilder() {
    CookedOut._defaults(this);
  }

  CookedOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _recipeId = $v.recipeId;
      _user = $v.user.toBuilder();
      _note = $v.note;
      _photo = $v.photo?.toBuilder();
      _photos = $v.photos?.toBuilder();
      _stars = $v.stars;
      _createdAt = $v.createdAt;
      _reactions = $v.reactions?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CookedOut other) {
    _$v = other as _$CookedOut;
  }

  @override
  void update(void Function(CookedOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CookedOut build() => _build();

  _$CookedOut _build() {
    _$CookedOut _$result;
    try {
      _$result = _$v ??
          _$CookedOut._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'CookedOut', 'id'),
            recipeId: BuiltValueNullFieldError.checkNotNull(
                recipeId, r'CookedOut', 'recipeId'),
            user: user.build(),
            note: note,
            photo: _photo?.build(),
            photos: _photos?.build(),
            stars: stars,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'CookedOut', 'createdAt'),
            reactions: _reactions?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();

        _$failedField = 'photo';
        _photo?.build();
        _$failedField = 'photos';
        _photos?.build();

        _$failedField = 'reactions';
        _reactions?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CookedOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
