// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reject_suggestion_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RejectSuggestionIn extends RejectSuggestionIn {
  @override
  final String? mergeIntoId;

  factory _$RejectSuggestionIn(
          [void Function(RejectSuggestionInBuilder)? updates]) =>
      (RejectSuggestionInBuilder()..update(updates))._build();

  _$RejectSuggestionIn._({this.mergeIntoId}) : super._();
  @override
  RejectSuggestionIn rebuild(
          void Function(RejectSuggestionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RejectSuggestionInBuilder toBuilder() =>
      RejectSuggestionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RejectSuggestionIn && mergeIntoId == other.mergeIntoId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mergeIntoId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RejectSuggestionIn')
          ..add('mergeIntoId', mergeIntoId))
        .toString();
  }
}

class RejectSuggestionInBuilder
    implements Builder<RejectSuggestionIn, RejectSuggestionInBuilder> {
  _$RejectSuggestionIn? _$v;

  String? _mergeIntoId;
  String? get mergeIntoId => _$this._mergeIntoId;
  set mergeIntoId(String? mergeIntoId) => _$this._mergeIntoId = mergeIntoId;

  RejectSuggestionInBuilder() {
    RejectSuggestionIn._defaults(this);
  }

  RejectSuggestionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mergeIntoId = $v.mergeIntoId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RejectSuggestionIn other) {
    _$v = other as _$RejectSuggestionIn;
  }

  @override
  void update(void Function(RejectSuggestionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RejectSuggestionIn build() => _build();

  _$RejectSuggestionIn _build() {
    final _$result = _$v ??
        _$RejectSuggestionIn._(
          mergeIntoId: mergeIntoId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
