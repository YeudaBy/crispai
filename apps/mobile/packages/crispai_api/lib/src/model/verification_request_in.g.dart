// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_request_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$VerificationRequestIn extends VerificationRequestIn {
  @override
  final VerificationKind kind;
  @override
  final BuiltList<String> links;
  @override
  final String? statement;

  factory _$VerificationRequestIn(
          [void Function(VerificationRequestInBuilder)? updates]) =>
      (VerificationRequestInBuilder()..update(updates))._build();

  _$VerificationRequestIn._(
      {required this.kind, required this.links, this.statement})
      : super._();
  @override
  VerificationRequestIn rebuild(
          void Function(VerificationRequestInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  VerificationRequestInBuilder toBuilder() =>
      VerificationRequestInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is VerificationRequestIn &&
        kind == other.kind &&
        links == other.links &&
        statement == other.statement;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, links.hashCode);
    _$hash = $jc(_$hash, statement.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'VerificationRequestIn')
          ..add('kind', kind)
          ..add('links', links)
          ..add('statement', statement))
        .toString();
  }
}

class VerificationRequestInBuilder
    implements Builder<VerificationRequestIn, VerificationRequestInBuilder> {
  _$VerificationRequestIn? _$v;

  VerificationKind? _kind;
  VerificationKind? get kind => _$this._kind;
  set kind(VerificationKind? kind) => _$this._kind = kind;

  ListBuilder<String>? _links;
  ListBuilder<String> get links => _$this._links ??= ListBuilder<String>();
  set links(ListBuilder<String>? links) => _$this._links = links;

  String? _statement;
  String? get statement => _$this._statement;
  set statement(String? statement) => _$this._statement = statement;

  VerificationRequestInBuilder() {
    VerificationRequestIn._defaults(this);
  }

  VerificationRequestInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _links = $v.links.toBuilder();
      _statement = $v.statement;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(VerificationRequestIn other) {
    _$v = other as _$VerificationRequestIn;
  }

  @override
  void update(void Function(VerificationRequestInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  VerificationRequestIn build() => _build();

  _$VerificationRequestIn _build() {
    _$VerificationRequestIn _$result;
    try {
      _$result = _$v ??
          _$VerificationRequestIn._(
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'VerificationRequestIn', 'kind'),
            links: links.build(),
            statement: statement,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'links';
        links.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'VerificationRequestIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
