// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'readiness.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Readiness extends Readiness {
  @override
  final CheckStatus status;
  @override
  final BuiltMap<String, CheckStatus> checks;

  factory _$Readiness([void Function(ReadinessBuilder)? updates]) =>
      (ReadinessBuilder()..update(updates))._build();

  _$Readiness._({required this.status, required this.checks}) : super._();
  @override
  Readiness rebuild(void Function(ReadinessBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReadinessBuilder toBuilder() => ReadinessBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Readiness &&
        status == other.status &&
        checks == other.checks;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, checks.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Readiness')
          ..add('status', status)
          ..add('checks', checks))
        .toString();
  }
}

class ReadinessBuilder implements Builder<Readiness, ReadinessBuilder> {
  _$Readiness? _$v;

  CheckStatus? _status;
  CheckStatus? get status => _$this._status;
  set status(CheckStatus? status) => _$this._status = status;

  MapBuilder<String, CheckStatus>? _checks;
  MapBuilder<String, CheckStatus> get checks =>
      _$this._checks ??= MapBuilder<String, CheckStatus>();
  set checks(MapBuilder<String, CheckStatus>? checks) =>
      _$this._checks = checks;

  ReadinessBuilder() {
    Readiness._defaults(this);
  }

  ReadinessBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _checks = $v.checks.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Readiness other) {
    _$v = other as _$Readiness;
  }

  @override
  void update(void Function(ReadinessBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Readiness build() => _build();

  _$Readiness _build() {
    _$Readiness _$result;
    try {
      _$result = _$v ??
          _$Readiness._(
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'Readiness', 'status'),
            checks: checks.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'checks';
        checks.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Readiness', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
