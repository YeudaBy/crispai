// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'relationship.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Relationship extends Relationship {
  @override
  final bool following;
  @override
  final bool followedBy;
  @override
  final bool blocked;

  factory _$Relationship([void Function(RelationshipBuilder)? updates]) =>
      (RelationshipBuilder()..update(updates))._build();

  _$Relationship._(
      {required this.following,
      required this.followedBy,
      required this.blocked})
      : super._();
  @override
  Relationship rebuild(void Function(RelationshipBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RelationshipBuilder toBuilder() => RelationshipBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Relationship &&
        following == other.following &&
        followedBy == other.followedBy &&
        blocked == other.blocked;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, following.hashCode);
    _$hash = $jc(_$hash, followedBy.hashCode);
    _$hash = $jc(_$hash, blocked.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Relationship')
          ..add('following', following)
          ..add('followedBy', followedBy)
          ..add('blocked', blocked))
        .toString();
  }
}

class RelationshipBuilder
    implements Builder<Relationship, RelationshipBuilder> {
  _$Relationship? _$v;

  bool? _following;
  bool? get following => _$this._following;
  set following(bool? following) => _$this._following = following;

  bool? _followedBy;
  bool? get followedBy => _$this._followedBy;
  set followedBy(bool? followedBy) => _$this._followedBy = followedBy;

  bool? _blocked;
  bool? get blocked => _$this._blocked;
  set blocked(bool? blocked) => _$this._blocked = blocked;

  RelationshipBuilder() {
    Relationship._defaults(this);
  }

  RelationshipBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _following = $v.following;
      _followedBy = $v.followedBy;
      _blocked = $v.blocked;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Relationship other) {
    _$v = other as _$Relationship;
  }

  @override
  void update(void Function(RelationshipBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Relationship build() => _build();

  _$Relationship _build() {
    final _$result = _$v ??
        _$Relationship._(
          following: BuiltValueNullFieldError.checkNotNull(
              following, r'Relationship', 'following'),
          followedBy: BuiltValueNullFieldError.checkNotNull(
              followedBy, r'Relationship', 'followedBy'),
          blocked: BuiltValueNullFieldError.checkNotNull(
              blocked, r'Relationship', 'blocked'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
