// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_verification.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminVerification extends AdminVerification {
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
  @override
  final UserSummary user;
  @override
  final UserSummary? reviewer;
  @override
  final DateTime accountCreatedAt;
  @override
  final int recipeCount;
  @override
  final int followerCount;
  @override
  final bool mfaEnabled;

  factory _$AdminVerification(
          [void Function(AdminVerificationBuilder)? updates]) =>
      (AdminVerificationBuilder()..update(updates))._build();

  _$AdminVerification._(
      {required this.id,
      required this.kind,
      required this.status,
      required this.links,
      this.statement,
      required this.proofCode,
      this.reviewNote,
      this.decidedAt,
      required this.createdAt,
      required this.user,
      this.reviewer,
      required this.accountCreatedAt,
      required this.recipeCount,
      required this.followerCount,
      required this.mfaEnabled})
      : super._();
  @override
  AdminVerification rebuild(void Function(AdminVerificationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminVerificationBuilder toBuilder() =>
      AdminVerificationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminVerification &&
        id == other.id &&
        kind == other.kind &&
        status == other.status &&
        links == other.links &&
        statement == other.statement &&
        proofCode == other.proofCode &&
        reviewNote == other.reviewNote &&
        decidedAt == other.decidedAt &&
        createdAt == other.createdAt &&
        user == other.user &&
        reviewer == other.reviewer &&
        accountCreatedAt == other.accountCreatedAt &&
        recipeCount == other.recipeCount &&
        followerCount == other.followerCount &&
        mfaEnabled == other.mfaEnabled;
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
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jc(_$hash, reviewer.hashCode);
    _$hash = $jc(_$hash, accountCreatedAt.hashCode);
    _$hash = $jc(_$hash, recipeCount.hashCode);
    _$hash = $jc(_$hash, followerCount.hashCode);
    _$hash = $jc(_$hash, mfaEnabled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminVerification')
          ..add('id', id)
          ..add('kind', kind)
          ..add('status', status)
          ..add('links', links)
          ..add('statement', statement)
          ..add('proofCode', proofCode)
          ..add('reviewNote', reviewNote)
          ..add('decidedAt', decidedAt)
          ..add('createdAt', createdAt)
          ..add('user', user)
          ..add('reviewer', reviewer)
          ..add('accountCreatedAt', accountCreatedAt)
          ..add('recipeCount', recipeCount)
          ..add('followerCount', followerCount)
          ..add('mfaEnabled', mfaEnabled))
        .toString();
  }
}

class AdminVerificationBuilder
    implements Builder<AdminVerification, AdminVerificationBuilder> {
  _$AdminVerification? _$v;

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

  UserSummaryBuilder? _user;
  UserSummaryBuilder get user => _$this._user ??= UserSummaryBuilder();
  set user(UserSummaryBuilder? user) => _$this._user = user;

  UserSummaryBuilder? _reviewer;
  UserSummaryBuilder get reviewer => _$this._reviewer ??= UserSummaryBuilder();
  set reviewer(UserSummaryBuilder? reviewer) => _$this._reviewer = reviewer;

  DateTime? _accountCreatedAt;
  DateTime? get accountCreatedAt => _$this._accountCreatedAt;
  set accountCreatedAt(DateTime? accountCreatedAt) =>
      _$this._accountCreatedAt = accountCreatedAt;

  int? _recipeCount;
  int? get recipeCount => _$this._recipeCount;
  set recipeCount(int? recipeCount) => _$this._recipeCount = recipeCount;

  int? _followerCount;
  int? get followerCount => _$this._followerCount;
  set followerCount(int? followerCount) =>
      _$this._followerCount = followerCount;

  bool? _mfaEnabled;
  bool? get mfaEnabled => _$this._mfaEnabled;
  set mfaEnabled(bool? mfaEnabled) => _$this._mfaEnabled = mfaEnabled;

  AdminVerificationBuilder() {
    AdminVerification._defaults(this);
  }

  AdminVerificationBuilder get _$this {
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
      _user = $v.user.toBuilder();
      _reviewer = $v.reviewer?.toBuilder();
      _accountCreatedAt = $v.accountCreatedAt;
      _recipeCount = $v.recipeCount;
      _followerCount = $v.followerCount;
      _mfaEnabled = $v.mfaEnabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminVerification other) {
    _$v = other as _$AdminVerification;
  }

  @override
  void update(void Function(AdminVerificationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminVerification build() => _build();

  _$AdminVerification _build() {
    _$AdminVerification _$result;
    try {
      _$result = _$v ??
          _$AdminVerification._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AdminVerification', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'AdminVerification', 'kind'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'AdminVerification', 'status'),
            links: links.build(),
            statement: statement,
            proofCode: BuiltValueNullFieldError.checkNotNull(
                proofCode, r'AdminVerification', 'proofCode'),
            reviewNote: reviewNote,
            decidedAt: decidedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AdminVerification', 'createdAt'),
            user: user.build(),
            reviewer: _reviewer?.build(),
            accountCreatedAt: BuiltValueNullFieldError.checkNotNull(
                accountCreatedAt, r'AdminVerification', 'accountCreatedAt'),
            recipeCount: BuiltValueNullFieldError.checkNotNull(
                recipeCount, r'AdminVerification', 'recipeCount'),
            followerCount: BuiltValueNullFieldError.checkNotNull(
                followerCount, r'AdminVerification', 'followerCount'),
            mfaEnabled: BuiltValueNullFieldError.checkNotNull(
                mfaEnabled, r'AdminVerification', 'mfaEnabled'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'links';
        links.build();

        _$failedField = 'user';
        user.build();
        _$failedField = 'reviewer';
        _reviewer?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminVerification', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
