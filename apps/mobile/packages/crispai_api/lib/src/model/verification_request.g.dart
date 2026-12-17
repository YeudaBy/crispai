// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$VerificationRequest extends VerificationRequest {
  @override
  final String id;
  @override
  final VerificationKind kind;
  @override
  final VerificationStatus status;
  @override
  final BuiltList<String> links;
  @override
  final String? statement;
  @override
  final String proofCode;
  @override
  final String? reviewNote;
  @override
  final DateTime? decidedAt;
  @override
  final DateTime createdAt;

  factory _$VerificationRequest(
          [void Function(VerificationRequestBuilder)? updates]) =>
      (VerificationRequestBuilder()..update(updates))._build();

  _$VerificationRequest._(
      {required this.id,
      required this.kind,
      required this.status,
      required this.links,
      this.statement,
      required this.proofCode,
      this.reviewNote,
      this.decidedAt,
      required this.createdAt})
      : super._();
  @override
  VerificationRequest rebuild(
          void Function(VerificationRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  VerificationRequestBuilder toBuilder() =>
      VerificationRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is VerificationRequest &&
        id == other.id &&
        kind == other.kind &&
        status == other.status &&
        links == other.links &&
        statement == other.statement &&
        proofCode == other.proofCode &&
        reviewNote == other.reviewNote &&
        decidedAt == other.decidedAt &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, links.hashCode);
    _$hash = $jc(_$hash, statement.hashCode);
    _$hash = $jc(_$hash, proofCode.hashCode);
    _$hash = $jc(_$hash, reviewNote.hashCode);
    _$hash = $jc(_$hash, decidedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'VerificationRequest')
          ..add('id', id)
          ..add('kind', kind)
          ..add('status', status)
          ..add('links', links)
          ..add('statement', statement)
          ..add('proofCode', proofCode)
          ..add('reviewNote', reviewNote)
          ..add('decidedAt', decidedAt)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class VerificationRequestBuilder
    implements Builder<VerificationRequest, VerificationRequestBuilder> {
  _$VerificationRequest? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  VerificationKind? _kind;
  VerificationKind? get kind => _$this._kind;
  set kind(VerificationKind? kind) => _$this._kind = kind;

  VerificationStatus? _status;
  VerificationStatus? get status => _$this._status;
  set status(VerificationStatus? status) => _$this._status = status;

  ListBuilder<String>? _links;
  ListBuilder<String> get links => _$this._links ??= ListBuilder<String>();
  set links(ListBuilder<String>? links) => _$this._links = links;

  String? _statement;
  String? get statement => _$this._statement;
  set statement(String? statement) => _$this._statement = statement;

  String? _proofCode;
  String? get proofCode => _$this._proofCode;
  set proofCode(String? proofCode) => _$this._proofCode = proofCode;

  String? _reviewNote;
  String? get reviewNote => _$this._reviewNote;
  set reviewNote(String? reviewNote) => _$this._reviewNote = reviewNote;

  DateTime? _decidedAt;
  DateTime? get decidedAt => _$this._decidedAt;
  set decidedAt(DateTime? decidedAt) => _$this._decidedAt = decidedAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  VerificationRequestBuilder() {
    VerificationRequest._defaults(this);
  }

  VerificationRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _status = $v.status;
      _links = $v.links.toBuilder();
      _statement = $v.statement;
      _proofCode = $v.proofCode;
      _reviewNote = $v.reviewNote;
      _decidedAt = $v.decidedAt;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(VerificationRequest other) {
    _$v = other as _$VerificationRequest;
  }

  @override
  void update(void Function(VerificationRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  VerificationRequest build() => _build();

  _$VerificationRequest _build() {
    _$VerificationRequest _$result;
    try {
      _$result = _$v ??
          _$VerificationRequest._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'VerificationRequest', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'VerificationRequest', 'kind'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'VerificationRequest', 'status'),
            links: links.build(),
            statement: statement,
            proofCode: BuiltValueNullFieldError.checkNotNull(
                proofCode, r'VerificationRequest', 'proofCode'),
            reviewNote: reviewNote,
            decidedAt: decidedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'VerificationRequest', 'createdAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'links';
        links.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'VerificationRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
