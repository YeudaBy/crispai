// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReactionIn extends ReactionIn {
  @override
  final ReactionEmoji emoji;

  factory _$ReactionIn([void Function(ReactionInBuilder)? updates]) =>
      (ReactionInBuilder()..update(updates))._build();

  _$ReactionIn._({required this.emoji}) : super._();
  @override
  ReactionIn rebuild(void Function(ReactionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReactionInBuilder toBuilder() => ReactionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReactionIn && emoji == other.emoji;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, emoji.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReactionIn')..add('emoji', emoji))
        .toString();
  }
}

class ReactionInBuilder implements Builder<ReactionIn, ReactionInBuilder> {
  _$ReactionIn? _$v;

  ReactionEmoji? _emoji;
  ReactionEmoji? get emoji => _$this._emoji;
  set emoji(ReactionEmoji? emoji) => _$this._emoji = emoji;

  ReactionInBuilder() {
    ReactionIn._defaults(this);
  }

  ReactionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _emoji = $v.emoji;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReactionIn other) {
    _$v = other as _$ReactionIn;
  }

  @override
  void update(void Function(ReactionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReactionIn build() => _build();

  _$ReactionIn _build() {
    final _$result = _$v ??
        _$ReactionIn._(
          emoji: BuiltValueNullFieldError.checkNotNull(
              emoji, r'ReactionIn', 'emoji'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
