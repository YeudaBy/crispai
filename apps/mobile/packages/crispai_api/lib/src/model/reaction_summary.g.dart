// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReactionSummary extends ReactionSummary {
  @override
  final BuiltList<ReactionCount>? counts;
  @override
  final ReactionEmoji? mine;

  factory _$ReactionSummary([void Function(ReactionSummaryBuilder)? updates]) =>
      (ReactionSummaryBuilder()..update(updates))._build();

  _$ReactionSummary._({this.counts, this.mine}) : super._();
  @override
  ReactionSummary rebuild(void Function(ReactionSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReactionSummaryBuilder toBuilder() => ReactionSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReactionSummary &&
        counts == other.counts &&
        mine == other.mine;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, counts.hashCode);
    _$hash = $jc(_$hash, mine.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReactionSummary')
          ..add('counts', counts)
          ..add('mine', mine))
        .toString();
  }
}

class ReactionSummaryBuilder
    implements Builder<ReactionSummary, ReactionSummaryBuilder> {
  _$ReactionSummary? _$v;

  ListBuilder<ReactionCount>? _counts;
  ListBuilder<ReactionCount> get counts =>
      _$this._counts ??= ListBuilder<ReactionCount>();
  set counts(ListBuilder<ReactionCount>? counts) => _$this._counts = counts;

  ReactionEmoji? _mine;
  ReactionEmoji? get mine => _$this._mine;
  set mine(ReactionEmoji? mine) => _$this._mine = mine;

  ReactionSummaryBuilder() {
    ReactionSummary._defaults(this);
  }

  ReactionSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _counts = $v.counts?.toBuilder();
      _mine = $v.mine;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReactionSummary other) {
    _$v = other as _$ReactionSummary;
  }

  @override
  void update(void Function(ReactionSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReactionSummary build() => _build();

  _$ReactionSummary _build() {
    _$ReactionSummary _$result;
    try {
      _$result = _$v ??
          _$ReactionSummary._(
            counts: _counts?.build(),
            mine: mine,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'counts';
        _counts?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReactionSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
