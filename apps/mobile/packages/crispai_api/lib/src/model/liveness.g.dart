// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'liveness.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Liveness extends Liveness {
  @override
  final CheckStatus status;

  factory _$Liveness([void Function(LivenessBuilder)? updates]) =>
      (LivenessBuilder()..update(updates))._build();

  _$Liveness._({required this.status}) : super._();
  @override
  Liveness rebuild(void Function(LivenessBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LivenessBuilder toBuilder() => LivenessBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Liveness && status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Liveness')..add('status', status))
        .toString();
  }
}

class LivenessBuilder implements Builder<Liveness, LivenessBuilder> {
  _$Liveness? _$v;

  CheckStatus? _status;
  CheckStatus? get status => _$this._status;
  set status(CheckStatus? status) => _$this._status = status;

  LivenessBuilder() {
    Liveness._defaults(this);
  }

  LivenessBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Liveness other) {
    _$v = other as _$Liveness;
  }

  @override
  void update(void Function(LivenessBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Liveness build() => _build();

  _$Liveness _build() {
    final _$result = _$v ??
        _$Liveness._(
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'Liveness', 'status'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
