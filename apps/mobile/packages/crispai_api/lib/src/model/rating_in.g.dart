// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RatingIn extends RatingIn {
  @override
  final int stars;

  factory _$RatingIn([void Function(RatingInBuilder)? updates]) =>
      (RatingInBuilder()..update(updates))._build();

  _$RatingIn._({required this.stars}) : super._();
  @override
  RatingIn rebuild(void Function(RatingInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingInBuilder toBuilder() => RatingInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RatingIn && stars == other.stars;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, stars.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RatingIn')..add('stars', stars))
        .toString();
  }
}

class RatingInBuilder implements Builder<RatingIn, RatingInBuilder> {
  _$RatingIn? _$v;

  int? _stars;
  int? get stars => _$this._stars;
  set stars(int? stars) => _$this._stars = stars;

  RatingInBuilder() {
    RatingIn._defaults(this);
  }

  RatingInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _stars = $v.stars;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RatingIn other) {
    _$v = other as _$RatingIn;
  }

  @override
  void update(void Function(RatingInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RatingIn build() => _build();

  _$RatingIn _build() {
    final _$result = _$v ??
        _$RatingIn._(
          stars: BuiltValueNullFieldError.checkNotNull(
              stars, r'RatingIn', 'stars'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
