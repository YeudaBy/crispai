// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReactionCount extends ReactionCount {
  @override
  final ReactionEmoji emoji;
  @override
  final int count;

  factory _$ReactionCount([void Function(ReactionCountBuilder)? updates]) =>
      (ReactionCountBuilder()..update(updates))._build();

  _$ReactionCount._({required this.emoji, required this.count}) : super._();
  @override
  ReactionCount rebuild(void Function(ReactionCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReactionCountBuilder toBuilder() => ReactionCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReactionCount &&
        emoji == other.emoji &&
        count == other.count;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, emoji.hashCode);
    _$hash = $jc(_$hash, count.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReactionCount')
          ..add('emoji', emoji)
          ..add('count', count))
        .toString();
  }
}

class ReactionCountBuilder
    implements Builder<ReactionCount, ReactionCountBuilder> {
  _$ReactionCount? _$v;

  ReactionEmoji? _emoji;
  ReactionEmoji? get emoji => _$this._emoji;
  set emoji(ReactionEmoji? emoji) => _$this._emoji = emoji;

  int? _count;
  int? get count => _$this._count;
  set count(int? count) => _$this._count = count;

  ReactionCountBuilder() {
    ReactionCount._defaults(this);
  }

  ReactionCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _emoji = $v.emoji;
      _count = $v.count;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReactionCount other) {
    _$v = other as _$ReactionCount;
  }

  @override
  void update(void Function(ReactionCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReactionCount build() => _build();

  _$ReactionCount _build() {
    final _$result = _$v ??
        _$ReactionCount._(
          emoji: BuiltValueNullFieldError.checkNotNull(
              emoji, r'ReactionCount', 'emoji'),
          count: BuiltValueNullFieldError.checkNotNull(
              count, r'ReactionCount', 'count'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
