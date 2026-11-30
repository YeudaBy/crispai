// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revision.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Revision extends Revision {
  @override
  final int revisionNumber;
  @override
  final DateTime createdAt;

  factory _$Revision([void Function(RevisionBuilder)? updates]) =>
      (RevisionBuilder()..update(updates))._build();

  _$Revision._({required this.revisionNumber, required this.createdAt})
      : super._();
  @override
  Revision rebuild(void Function(RevisionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RevisionBuilder toBuilder() => RevisionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Revision &&
        revisionNumber == other.revisionNumber &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, revisionNumber.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Revision')
          ..add('revisionNumber', revisionNumber)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class RevisionBuilder implements Builder<Revision, RevisionBuilder> {
  _$Revision? _$v;

  int? _revisionNumber;
  int? get revisionNumber => _$this._revisionNumber;
  set revisionNumber(int? revisionNumber) =>
      _$this._revisionNumber = revisionNumber;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  RevisionBuilder() {
    Revision._defaults(this);
  }

  RevisionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _revisionNumber = $v.revisionNumber;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Revision other) {
    _$v = other as _$Revision;
  }

  @override
  void update(void Function(RevisionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Revision build() => _build();

  _$Revision _build() {
    final _$result = _$v ??
        _$Revision._(
          revisionNumber: BuiltValueNullFieldError.checkNotNull(
              revisionNumber, r'Revision', 'revisionNumber'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'Revision', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
