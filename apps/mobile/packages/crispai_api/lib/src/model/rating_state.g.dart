// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RatingState extends RatingState {
  @override
  final int? rating;
  @override
  final String? ratingAvg;
  @override
  final int ratingCount;

  factory _$RatingState([void Function(RatingStateBuilder)? updates]) =>
      (RatingStateBuilder()..update(updates))._build();

  _$RatingState._({this.rating, this.ratingAvg, required this.ratingCount})
      : super._();
  @override
  RatingState rebuild(void Function(RatingStateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingStateBuilder toBuilder() => RatingStateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RatingState &&
        rating == other.rating &&
        ratingAvg == other.ratingAvg &&
        ratingCount == other.ratingCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rating.hashCode);
    _$hash = $jc(_$hash, ratingAvg.hashCode);
    _$hash = $jc(_$hash, ratingCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RatingState')
          ..add('rating', rating)
          ..add('ratingAvg', ratingAvg)
          ..add('ratingCount', ratingCount))
        .toString();
  }
}

class RatingStateBuilder implements Builder<RatingState, RatingStateBuilder> {
  _$RatingState? _$v;

  int? _rating;
  int? get rating => _$this._rating;
  set rating(int? rating) => _$this._rating = rating;

  String? _ratingAvg;
  String? get ratingAvg => _$this._ratingAvg;
  set ratingAvg(String? ratingAvg) => _$this._ratingAvg = ratingAvg;

  int? _ratingCount;
  int? get ratingCount => _$this._ratingCount;
  set ratingCount(int? ratingCount) => _$this._ratingCount = ratingCount;

  RatingStateBuilder() {
    RatingState._defaults(this);
  }

  RatingStateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rating = $v.rating;
      _ratingAvg = $v.ratingAvg;
      _ratingCount = $v.ratingCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RatingState other) {
    _$v = other as _$RatingState;
  }

  @override
  void update(void Function(RatingStateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RatingState build() => _build();

  _$RatingState _build() {
    final _$result = _$v ??
        _$RatingState._(
          rating: rating,
          ratingAvg: ratingAvg,
          ratingCount: BuiltValueNullFieldError.checkNotNull(
              ratingCount, r'RatingState', 'ratingCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
