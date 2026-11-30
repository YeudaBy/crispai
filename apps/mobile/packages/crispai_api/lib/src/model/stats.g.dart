// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Stats extends Stats {
  @override
  final int likes;
  @override
  final int saves;
  @override
  final int comments;
  @override
  final int cooked;
  @override
  final int forks;
  @override
  final String? ratingAvg;
  @override
  final int ratingCount;

  factory _$Stats([void Function(StatsBuilder)? updates]) =>
      (StatsBuilder()..update(updates))._build();

  _$Stats._(
      {required this.likes,
      required this.saves,
      required this.comments,
      required this.cooked,
      required this.forks,
      this.ratingAvg,
      required this.ratingCount})
      : super._();
  @override
  Stats rebuild(void Function(StatsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StatsBuilder toBuilder() => StatsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Stats &&
        likes == other.likes &&
        saves == other.saves &&
        comments == other.comments &&
        cooked == other.cooked &&
        forks == other.forks &&
        ratingAvg == other.ratingAvg &&
        ratingCount == other.ratingCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, likes.hashCode);
    _$hash = $jc(_$hash, saves.hashCode);
    _$hash = $jc(_$hash, comments.hashCode);
    _$hash = $jc(_$hash, cooked.hashCode);
    _$hash = $jc(_$hash, forks.hashCode);
    _$hash = $jc(_$hash, ratingAvg.hashCode);
    _$hash = $jc(_$hash, ratingCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Stats')
          ..add('likes', likes)
          ..add('saves', saves)
          ..add('comments', comments)
          ..add('cooked', cooked)
          ..add('forks', forks)
          ..add('ratingAvg', ratingAvg)
          ..add('ratingCount', ratingCount))
        .toString();
  }
}

class StatsBuilder implements Builder<Stats, StatsBuilder> {
  _$Stats? _$v;

  int? _likes;
  int? get likes => _$this._likes;
  set likes(int? likes) => _$this._likes = likes;

  int? _saves;
  int? get saves => _$this._saves;
  set saves(int? saves) => _$this._saves = saves;

  int? _comments;
  int? get comments => _$this._comments;
  set comments(int? comments) => _$this._comments = comments;

  int? _cooked;
  int? get cooked => _$this._cooked;
  set cooked(int? cooked) => _$this._cooked = cooked;

  int? _forks;
  int? get forks => _$this._forks;
  set forks(int? forks) => _$this._forks = forks;

  String? _ratingAvg;
  String? get ratingAvg => _$this._ratingAvg;
  set ratingAvg(String? ratingAvg) => _$this._ratingAvg = ratingAvg;

  int? _ratingCount;
  int? get ratingCount => _$this._ratingCount;
  set ratingCount(int? ratingCount) => _$this._ratingCount = ratingCount;

  StatsBuilder() {
    Stats._defaults(this);
  }

  StatsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _likes = $v.likes;
      _saves = $v.saves;
      _comments = $v.comments;
      _cooked = $v.cooked;
      _forks = $v.forks;
      _ratingAvg = $v.ratingAvg;
      _ratingCount = $v.ratingCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Stats other) {
    _$v = other as _$Stats;
  }

  @override
  void update(void Function(StatsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Stats build() => _build();

  _$Stats _build() {
    final _$result = _$v ??
        _$Stats._(
          likes:
              BuiltValueNullFieldError.checkNotNull(likes, r'Stats', 'likes'),
          saves:
              BuiltValueNullFieldError.checkNotNull(saves, r'Stats', 'saves'),
          comments: BuiltValueNullFieldError.checkNotNull(
              comments, r'Stats', 'comments'),
          cooked:
              BuiltValueNullFieldError.checkNotNull(cooked, r'Stats', 'cooked'),
          forks:
              BuiltValueNullFieldError.checkNotNull(forks, r'Stats', 'forks'),
          ratingAvg: ratingAvg,
          ratingCount: BuiltValueNullFieldError.checkNotNull(
              ratingCount, r'Stats', 'ratingCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
