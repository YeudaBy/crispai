// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_verification.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MyVerification extends MyVerification {
  @override
  final VerificationKind? kind;
  @override
  final bool eligible;
  @override
  final BuiltList<EligibilityItem> checks;
  @override
  final VerificationRequest? request;

  factory _$MyVerification([void Function(MyVerificationBuilder)? updates]) =>
      (MyVerificationBuilder()..update(updates))._build();

  _$MyVerification._(
      {this.kind, required this.eligible, required this.checks, this.request})
      : super._();
  @override
  MyVerification rebuild(void Function(MyVerificationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MyVerificationBuilder toBuilder() => MyVerificationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MyVerification &&
        kind == other.kind &&
        eligible == other.eligible &&
        checks == other.checks &&
        request == other.request;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, eligible.hashCode);
    _$hash = $jc(_$hash, checks.hashCode);
    _$hash = $jc(_$hash, request.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MyVerification')
          ..add('kind', kind)
          ..add('eligible', eligible)
          ..add('checks', checks)
          ..add('request', request))
        .toString();
  }
}

class MyVerificationBuilder
    implements Builder<MyVerification, MyVerificationBuilder> {
  _$MyVerification? _$v;

  VerificationKind? _kind;
  VerificationKind? get kind => _$this._kind;
  set kind(VerificationKind? kind) => _$this._kind = kind;

  bool? _eligible;
  bool? get eligible => _$this._eligible;
  set eligible(bool? eligible) => _$this._eligible = eligible;

  ListBuilder<EligibilityItem>? _checks;
  ListBuilder<EligibilityItem> get checks =>
      _$this._checks ??= ListBuilder<EligibilityItem>();
  set checks(ListBuilder<EligibilityItem>? checks) => _$this._checks = checks;

  VerificationRequestBuilder? _request;
  VerificationRequestBuilder get request =>
      _$this._request ??= VerificationRequestBuilder();
  set request(VerificationRequestBuilder? request) => _$this._request = request;

  MyVerificationBuilder() {
    MyVerification._defaults(this);
  }

  MyVerificationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _eligible = $v.eligible;
      _checks = $v.checks.toBuilder();
      _request = $v.request?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MyVerification other) {
    _$v = other as _$MyVerification;
  }

  @override
  void update(void Function(MyVerificationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MyVerification build() => _build();

  _$MyVerification _build() {
    _$MyVerification _$result;
    try {
      _$result = _$v ??
          _$MyVerification._(
            kind: kind,
            eligible: BuiltValueNullFieldError.checkNotNull(
                eligible, r'MyVerification', 'eligible'),
            checks: checks.build(),
            request: _request?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'checks';
        checks.build();
        _$failedField = 'request';
        _request?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MyVerification', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
