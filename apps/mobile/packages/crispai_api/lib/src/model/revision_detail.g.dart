// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revision_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RevisionDetail extends RevisionDetail {
  @override
  final int revisionNumber;
  @override
  final DateTime createdAt;
  @override
  final RecipeDocument snapshot;

  factory _$RevisionDetail([void Function(RevisionDetailBuilder)? updates]) =>
      (RevisionDetailBuilder()..update(updates))._build();

  _$RevisionDetail._(
      {required this.revisionNumber,
      required this.createdAt,
      required this.snapshot})
      : super._();
  @override
  RevisionDetail rebuild(void Function(RevisionDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RevisionDetailBuilder toBuilder() => RevisionDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RevisionDetail &&
        revisionNumber == other.revisionNumber &&
        createdAt == other.createdAt &&
        snapshot == other.snapshot;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, revisionNumber.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, snapshot.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RevisionDetail')
          ..add('revisionNumber', revisionNumber)
          ..add('createdAt', createdAt)
          ..add('snapshot', snapshot))
        .toString();
  }
}

class RevisionDetailBuilder
    implements Builder<RevisionDetail, RevisionDetailBuilder> {
  _$RevisionDetail? _$v;

  int? _revisionNumber;
  int? get revisionNumber => _$this._revisionNumber;
  set revisionNumber(int? revisionNumber) =>
      _$this._revisionNumber = revisionNumber;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  RecipeDocumentBuilder? _snapshot;
  RecipeDocumentBuilder get snapshot =>
      _$this._snapshot ??= RecipeDocumentBuilder();
  set snapshot(RecipeDocumentBuilder? snapshot) => _$this._snapshot = snapshot;

  RevisionDetailBuilder() {
    RevisionDetail._defaults(this);
  }

  RevisionDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _revisionNumber = $v.revisionNumber;
      _createdAt = $v.createdAt;
      _snapshot = $v.snapshot.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RevisionDetail other) {
    _$v = other as _$RevisionDetail;
  }

  @override
  void update(void Function(RevisionDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RevisionDetail build() => _build();

  _$RevisionDetail _build() {
    _$RevisionDetail _$result;
    try {
      _$result = _$v ??
          _$RevisionDetail._(
            revisionNumber: BuiltValueNullFieldError.checkNotNull(
                revisionNumber, r'RevisionDetail', 'revisionNumber'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'RevisionDetail', 'createdAt'),
            snapshot: snapshot.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'snapshot';
        snapshot.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RevisionDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
