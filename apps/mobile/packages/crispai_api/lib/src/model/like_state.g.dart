// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'like_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LikeState extends LikeState {
  @override
  final bool liked;
  @override
  final int likeCount;

  factory _$LikeState([void Function(LikeStateBuilder)? updates]) =>
      (LikeStateBuilder()..update(updates))._build();

  _$LikeState._({required this.liked, required this.likeCount}) : super._();
  @override
  LikeState rebuild(void Function(LikeStateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LikeStateBuilder toBuilder() => LikeStateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LikeState &&
        liked == other.liked &&
        likeCount == other.likeCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, liked.hashCode);
    _$hash = $jc(_$hash, likeCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LikeState')
          ..add('liked', liked)
          ..add('likeCount', likeCount))
        .toString();
  }
}

class LikeStateBuilder implements Builder<LikeState, LikeStateBuilder> {
  _$LikeState? _$v;

  bool? _liked;
  bool? get liked => _$this._liked;
  set liked(bool? liked) => _$this._liked = liked;

  int? _likeCount;
  int? get likeCount => _$this._likeCount;
  set likeCount(int? likeCount) => _$this._likeCount = likeCount;

  LikeStateBuilder() {
    LikeState._defaults(this);
  }

  LikeStateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _liked = $v.liked;
      _likeCount = $v.likeCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LikeState other) {
    _$v = other as _$LikeState;
  }

  @override
  void update(void Function(LikeStateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LikeState build() => _build();

  _$LikeState _build() {
    final _$result = _$v ??
        _$LikeState._(
          liked: BuiltValueNullFieldError.checkNotNull(
              liked, r'LikeState', 'liked'),
          likeCount: BuiltValueNullFieldError.checkNotNull(
              likeCount, r'LikeState', 'likeCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
