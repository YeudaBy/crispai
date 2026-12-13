// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $DraftsTable extends Drafts with TableInfo<$DraftsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta('localId');
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta('serverId');
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localRevisionMeta = const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
    'local_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedRevisionMeta = const VerificationMeta('syncedRevision');
  @override
  late final GeneratedColumn<int> syncedRevision = GeneratedColumn<int>(
    'synced_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _conflictVersionMeta = const VerificationMeta('conflictVersion');
  @override
  late final GeneratedColumn<int> conflictVersion = GeneratedColumn<int>(
    'conflict_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishRequestedMeta = const VerificationMeta('publishRequested');
  @override
  late final GeneratedColumn<bool> publishRequested = GeneratedColumn<bool>(
    'publish_requested',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("publish_requested" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    ownerId,
    serverId,
    form,
    base,
    localRevision,
    syncedRevision,
    conflictVersion,
    syncError,
    publishRequested,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(Insertable<DraftRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(_localIdMeta, localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta));
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('form')) {
      context.handle(_formMeta, form.isAcceptableOrUnknown(data['form']!, _formMeta));
    } else if (isInserting) {
      context.missing(_formMeta);
    }
    if (data.containsKey('base')) {
      context.handle(_baseMeta, base.isAcceptableOrUnknown(data['base']!, _baseMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
        _localRevisionMeta,
        localRevision.isAcceptableOrUnknown(data['local_revision']!, _localRevisionMeta),
      );
    }
    if (data.containsKey('synced_revision')) {
      context.handle(
        _syncedRevisionMeta,
        syncedRevision.isAcceptableOrUnknown(data['synced_revision']!, _syncedRevisionMeta),
      );
    }
    if (data.containsKey('conflict_version')) {
      context.handle(
        _conflictVersionMeta,
        conflictVersion.isAcceptableOrUnknown(data['conflict_version']!, _conflictVersionMeta),
      );
    }
    if (data.containsKey('sync_error')) {
      context.handle(
        _syncErrorMeta,
        syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta),
      );
    }
    if (data.containsKey('publish_requested')) {
      context.handle(
        _publishRequestedMeta,
        publishRequested.isAcceptableOrUnknown(data['publish_requested']!, _publishRequestedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      form: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}form'])!,
      base: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}base']),
      localRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_revision'],
      )!,
      syncedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_revision'],
      )!,
      conflictVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conflict_version'],
      ),
      syncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error'],
      ),
      publishRequested: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}publish_requested'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String localId;
  final String ownerId;
  final String? serverId;
  final String form;
  final String? base;
  final int localRevision;
  final int syncedRevision;
  final int? conflictVersion;
  final String? syncError;
  final bool publishRequested;
  final DateTime updatedAt;
  const DraftRow({
    required this.localId,
    required this.ownerId,
    this.serverId,
    required this.form,
    this.base,
    required this.localRevision,
    required this.syncedRevision,
    this.conflictVersion,
    this.syncError,
    required this.publishRequested,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<String>(localId);
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['form'] = Variable<String>(form);
    if (!nullToAbsent || base != null) {
      map['base'] = Variable<String>(base);
    }
    map['local_revision'] = Variable<int>(localRevision);
    map['synced_revision'] = Variable<int>(syncedRevision);
    if (!nullToAbsent || conflictVersion != null) {
      map['conflict_version'] = Variable<int>(conflictVersion);
    }
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    map['publish_requested'] = Variable<bool>(publishRequested);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      localId: Value(localId),
      ownerId: Value(ownerId),
      serverId: serverId == null && nullToAbsent ? const Value.absent() : Value(serverId),
      form: Value(form),
      base: base == null && nullToAbsent ? const Value.absent() : Value(base),
      localRevision: Value(localRevision),
      syncedRevision: Value(syncedRevision),
      conflictVersion: conflictVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictVersion),
      syncError: syncError == null && nullToAbsent ? const Value.absent() : Value(syncError),
      publishRequested: Value(publishRequested),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      localId: serializer.fromJson<String>(json['localId']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      form: serializer.fromJson<String>(json['form']),
      base: serializer.fromJson<String?>(json['base']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncedRevision: serializer.fromJson<int>(json['syncedRevision']),
      conflictVersion: serializer.fromJson<int?>(json['conflictVersion']),
      syncError: serializer.fromJson<String?>(json['syncError']),
      publishRequested: serializer.fromJson<bool>(json['publishRequested']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<String>(localId),
      'ownerId': serializer.toJson<String>(ownerId),
      'serverId': serializer.toJson<String?>(serverId),
      'form': serializer.toJson<String>(form),
      'base': serializer.toJson<String?>(base),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncedRevision': serializer.toJson<int>(syncedRevision),
      'conflictVersion': serializer.toJson<int?>(conflictVersion),
      'syncError': serializer.toJson<String?>(syncError),
      'publishRequested': serializer.toJson<bool>(publishRequested),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DraftRow copyWith({
    String? localId,
    String? ownerId,
    Value<String?> serverId = const Value.absent(),
    String? form,
    Value<String?> base = const Value.absent(),
    int? localRevision,
    int? syncedRevision,
    Value<int?> conflictVersion = const Value.absent(),
    Value<String?> syncError = const Value.absent(),
    bool? publishRequested,
    DateTime? updatedAt,
  }) => DraftRow(
    localId: localId ?? this.localId,
    ownerId: ownerId ?? this.ownerId,
    serverId: serverId.present ? serverId.value : this.serverId,
    form: form ?? this.form,
    base: base.present ? base.value : this.base,
    localRevision: localRevision ?? this.localRevision,
    syncedRevision: syncedRevision ?? this.syncedRevision,
    conflictVersion: conflictVersion.present ? conflictVersion.value : this.conflictVersion,
    syncError: syncError.present ? syncError.value : this.syncError,
    publishRequested: publishRequested ?? this.publishRequested,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      localId: data.localId.present ? data.localId.value : this.localId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      form: data.form.present ? data.form.value : this.form,
      base: data.base.present ? data.base.value : this.base,
      localRevision: data.localRevision.present ? data.localRevision.value : this.localRevision,
      syncedRevision: data.syncedRevision.present ? data.syncedRevision.value : this.syncedRevision,
      conflictVersion: data.conflictVersion.present
          ? data.conflictVersion.value
          : this.conflictVersion,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
      publishRequested: data.publishRequested.present
          ? data.publishRequested.value
          : this.publishRequested,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('localId: $localId, ')
          ..write('ownerId: $ownerId, ')
          ..write('serverId: $serverId, ')
          ..write('form: $form, ')
          ..write('base: $base, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncedRevision: $syncedRevision, ')
          ..write('conflictVersion: $conflictVersion, ')
          ..write('syncError: $syncError, ')
          ..write('publishRequested: $publishRequested, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    ownerId,
    serverId,
    form,
    base,
    localRevision,
    syncedRevision,
    conflictVersion,
    syncError,
    publishRequested,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.localId == this.localId &&
          other.ownerId == this.ownerId &&
          other.serverId == this.serverId &&
          other.form == this.form &&
          other.base == this.base &&
          other.localRevision == this.localRevision &&
          other.syncedRevision == this.syncedRevision &&
          other.conflictVersion == this.conflictVersion &&
          other.syncError == this.syncError &&
          other.publishRequested == this.publishRequested &&
          other.updatedAt == this.updatedAt);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> localId;
  final Value<String> ownerId;
  final Value<String?> serverId;
  final Value<String> form;
  final Value<String?> base;
  final Value<int> localRevision;
  final Value<int> syncedRevision;
  final Value<int?> conflictVersion;
  final Value<String?> syncError;
  final Value<bool> publishRequested;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DraftsCompanion({
    this.localId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.form = const Value.absent(),
    this.base = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncedRevision = const Value.absent(),
    this.conflictVersion = const Value.absent(),
    this.syncError = const Value.absent(),
    this.publishRequested = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String localId,
    required String ownerId,
    this.serverId = const Value.absent(),
    required String form,
    this.base = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncedRevision = const Value.absent(),
    this.conflictVersion = const Value.absent(),
    this.syncError = const Value.absent(),
    this.publishRequested = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : localId = Value(localId),
       ownerId = Value(ownerId),
       form = Value(form),
       updatedAt = Value(updatedAt);
  static Insertable<DraftRow> custom({
    Expression<String>? localId,
    Expression<String>? ownerId,
    Expression<String>? serverId,
    Expression<String>? form,
    Expression<String>? base,
    Expression<int>? localRevision,
    Expression<int>? syncedRevision,
    Expression<int>? conflictVersion,
    Expression<String>? syncError,
    Expression<bool>? publishRequested,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (ownerId != null) 'owner_id': ownerId,
      if (serverId != null) 'server_id': serverId,
      if (form != null) 'form': form,
      if (base != null) 'base': base,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncedRevision != null) 'synced_revision': syncedRevision,
      if (conflictVersion != null) 'conflict_version': conflictVersion,
      if (syncError != null) 'sync_error': syncError,
      if (publishRequested != null) 'publish_requested': publishRequested,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? localId,
    Value<String>? ownerId,
    Value<String?>? serverId,
    Value<String>? form,
    Value<String?>? base,
    Value<int>? localRevision,
    Value<int>? syncedRevision,
    Value<int?>? conflictVersion,
    Value<String?>? syncError,
    Value<bool>? publishRequested,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      localId: localId ?? this.localId,
      ownerId: ownerId ?? this.ownerId,
      serverId: serverId ?? this.serverId,
      form: form ?? this.form,
      base: base ?? this.base,
      localRevision: localRevision ?? this.localRevision,
      syncedRevision: syncedRevision ?? this.syncedRevision,
      conflictVersion: conflictVersion ?? this.conflictVersion,
      syncError: syncError ?? this.syncError,
      publishRequested: publishRequested ?? this.publishRequested,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncedRevision.present) {
      map['synced_revision'] = Variable<int>(syncedRevision.value);
    }
    if (conflictVersion.present) {
      map['conflict_version'] = Variable<int>(conflictVersion.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (publishRequested.present) {
      map['publish_requested'] = Variable<bool>(publishRequested.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('localId: $localId, ')
          ..write('ownerId: $ownerId, ')
          ..write('serverId: $serverId, ')
          ..write('form: $form, ')
          ..write('base: $base, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncedRevision: $syncedRevision, ')
          ..write('conflictVersion: $conflictVersion, ')
          ..write('syncError: $syncError, ')
          ..write('publishRequested: $publishRequested, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOpsTable extends SyncOps with TableInfo<$SyncOpsTable, SyncOpRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOpsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta('draftId');
  @override
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SyncKind>($SyncOpsTable.$converterkind);
  static const VerificationMeta _serverIdMeta = const VerificationMeta('serverId');
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, draftId, kind, serverId, attempts, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOpRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('draft_id')) {
      context.handle(_draftIdMeta, draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta));
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOpRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOpRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      kind: $SyncOpsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncOpsTable createAlias(String alias) {
    return $SyncOpsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncKind, String, String> $converterkind =
      const EnumNameConverter<SyncKind>(SyncKind.values);
}

class SyncOpRow extends DataClass implements Insertable<SyncOpRow> {
  final int id;
  final String draftId;
  final SyncKind kind;

  /// For `delete`: the recipe to delete (its draft row is already gone).
  final String? serverId;
  final int attempts;
  final DateTime createdAt;
  const SyncOpRow({
    required this.id,
    required this.draftId,
    required this.kind,
    this.serverId,
    required this.attempts,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['draft_id'] = Variable<String>(draftId);
    {
      map['kind'] = Variable<String>($SyncOpsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOpsCompanion toCompanion(bool nullToAbsent) {
    return SyncOpsCompanion(
      id: Value(id),
      draftId: Value(draftId),
      kind: Value(kind),
      serverId: serverId == null && nullToAbsent ? const Value.absent() : Value(serverId),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOpRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOpRow(
      id: serializer.fromJson<int>(json['id']),
      draftId: serializer.fromJson<String>(json['draftId']),
      kind: $SyncOpsTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      serverId: serializer.fromJson<String?>(json['serverId']),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'draftId': serializer.toJson<String>(draftId),
      'kind': serializer.toJson<String>($SyncOpsTable.$converterkind.toJson(kind)),
      'serverId': serializer.toJson<String?>(serverId),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncOpRow copyWith({
    int? id,
    String? draftId,
    SyncKind? kind,
    Value<String?> serverId = const Value.absent(),
    int? attempts,
    DateTime? createdAt,
  }) => SyncOpRow(
    id: id ?? this.id,
    draftId: draftId ?? this.draftId,
    kind: kind ?? this.kind,
    serverId: serverId.present ? serverId.value : this.serverId,
    attempts: attempts ?? this.attempts,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncOpRow copyWithCompanion(SyncOpsCompanion data) {
    return SyncOpRow(
      id: data.id.present ? data.id.value : this.id,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      kind: data.kind.present ? data.kind.value : this.kind,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOpRow(')
          ..write('id: $id, ')
          ..write('draftId: $draftId, ')
          ..write('kind: $kind, ')
          ..write('serverId: $serverId, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, draftId, kind, serverId, attempts, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOpRow &&
          other.id == this.id &&
          other.draftId == this.draftId &&
          other.kind == this.kind &&
          other.serverId == this.serverId &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt);
}

class SyncOpsCompanion extends UpdateCompanion<SyncOpRow> {
  final Value<int> id;
  final Value<String> draftId;
  final Value<SyncKind> kind;
  final Value<String?> serverId;
  final Value<int> attempts;
  final Value<DateTime> createdAt;
  const SyncOpsCompanion({
    this.id = const Value.absent(),
    this.draftId = const Value.absent(),
    this.kind = const Value.absent(),
    this.serverId = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncOpsCompanion.insert({
    this.id = const Value.absent(),
    required String draftId,
    required SyncKind kind,
    this.serverId = const Value.absent(),
    this.attempts = const Value.absent(),
    required DateTime createdAt,
  }) : draftId = Value(draftId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<SyncOpRow> custom({
    Expression<int>? id,
    Expression<String>? draftId,
    Expression<String>? kind,
    Expression<String>? serverId,
    Expression<int>? attempts,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (draftId != null) 'draft_id': draftId,
      if (kind != null) 'kind': kind,
      if (serverId != null) 'server_id': serverId,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncOpsCompanion copyWith({
    Value<int>? id,
    Value<String>? draftId,
    Value<SyncKind>? kind,
    Value<String?>? serverId,
    Value<int>? attempts,
    Value<DateTime>? createdAt,
  }) {
    return SyncOpsCompanion(
      id: id ?? this.id,
      draftId: draftId ?? this.draftId,
      kind: kind ?? this.kind,
      serverId: serverId ?? this.serverId,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($SyncOpsTable.$converterkind.toSql(kind.value));
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOpsCompanion(')
          ..write('id: $id, ')
          ..write('draftId: $draftId, ')
          ..write('kind: $kind, ')
          ..write('serverId: $serverId, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $OfflineRecipesTable extends OfflineRecipes
    with TableInfo<$OfflineRecipesTable, OfflineRecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineRecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta('recipeId');
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedAtMeta = const VerificationMeta('storedAt');
  @override
  late final GeneratedColumn<DateTime> storedAt = GeneratedColumn<DateTime>(
    'stored_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, recipeId, detail, storedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineRecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta, detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('stored_at')) {
      context.handle(
        _storedAtMeta,
        storedAt.isAcceptableOrUnknown(data['stored_at']!, _storedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_storedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, recipeId};
  @override
  OfflineRecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineRecipeRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      storedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}stored_at'],
      )!,
    );
  }

  @override
  $OfflineRecipesTable createAlias(String alias) {
    return $OfflineRecipesTable(attachedDatabase, alias);
  }
}

class OfflineRecipeRow extends DataClass implements Insertable<OfflineRecipeRow> {
  final String ownerId;
  final String recipeId;
  final String detail;
  final DateTime storedAt;
  const OfflineRecipeRow({
    required this.ownerId,
    required this.recipeId,
    required this.detail,
    required this.storedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['recipe_id'] = Variable<String>(recipeId);
    map['detail'] = Variable<String>(detail);
    map['stored_at'] = Variable<DateTime>(storedAt);
    return map;
  }

  OfflineRecipesCompanion toCompanion(bool nullToAbsent) {
    return OfflineRecipesCompanion(
      ownerId: Value(ownerId),
      recipeId: Value(recipeId),
      detail: Value(detail),
      storedAt: Value(storedAt),
    );
  }

  factory OfflineRecipeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineRecipeRow(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      recipeId: serializer.fromJson<String>(json['recipeId']),
      detail: serializer.fromJson<String>(json['detail']),
      storedAt: serializer.fromJson<DateTime>(json['storedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'recipeId': serializer.toJson<String>(recipeId),
      'detail': serializer.toJson<String>(detail),
      'storedAt': serializer.toJson<DateTime>(storedAt),
    };
  }

  OfflineRecipeRow copyWith({
    String? ownerId,
    String? recipeId,
    String? detail,
    DateTime? storedAt,
  }) => OfflineRecipeRow(
    ownerId: ownerId ?? this.ownerId,
    recipeId: recipeId ?? this.recipeId,
    detail: detail ?? this.detail,
    storedAt: storedAt ?? this.storedAt,
  );
  OfflineRecipeRow copyWithCompanion(OfflineRecipesCompanion data) {
    return OfflineRecipeRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      detail: data.detail.present ? data.detail.value : this.detail,
      storedAt: data.storedAt.present ? data.storedAt.value : this.storedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineRecipeRow(')
          ..write('ownerId: $ownerId, ')
          ..write('recipeId: $recipeId, ')
          ..write('detail: $detail, ')
          ..write('storedAt: $storedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, recipeId, detail, storedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineRecipeRow &&
          other.ownerId == this.ownerId &&
          other.recipeId == this.recipeId &&
          other.detail == this.detail &&
          other.storedAt == this.storedAt);
}

class OfflineRecipesCompanion extends UpdateCompanion<OfflineRecipeRow> {
  final Value<String> ownerId;
  final Value<String> recipeId;
  final Value<String> detail;
  final Value<DateTime> storedAt;
  final Value<int> rowid;
  const OfflineRecipesCompanion({
    this.ownerId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.detail = const Value.absent(),
    this.storedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineRecipesCompanion.insert({
    required String ownerId,
    required String recipeId,
    required String detail,
    required DateTime storedAt,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       recipeId = Value(recipeId),
       detail = Value(detail),
       storedAt = Value(storedAt);
  static Insertable<OfflineRecipeRow> custom({
    Expression<String>? ownerId,
    Expression<String>? recipeId,
    Expression<String>? detail,
    Expression<DateTime>? storedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (detail != null) 'detail': detail,
      if (storedAt != null) 'stored_at': storedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineRecipesCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? recipeId,
    Value<String>? detail,
    Value<DateTime>? storedAt,
    Value<int>? rowid,
  }) {
    return OfflineRecipesCompanion(
      ownerId: ownerId ?? this.ownerId,
      recipeId: recipeId ?? this.recipeId,
      detail: detail ?? this.detail,
      storedAt: storedAt ?? this.storedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (storedAt.present) {
      map['stored_at'] = Variable<DateTime>(storedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineRecipesCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('recipeId: $recipeId, ')
          ..write('detail: $detail, ')
          ..write('storedAt: $storedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CookingProgressEntriesTable extends CookingProgressEntries
    with TableInfo<$CookingProgressEntriesTable, CookingProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CookingProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta('recipeId');
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta('progress');
  @override
  late final GeneratedColumn<String> progress = GeneratedColumn<String>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, recipeId, progress, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cooking_progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CookingProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, recipeId};
  @override
  CookingProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CookingProgressRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CookingProgressEntriesTable createAlias(String alias) {
    return $CookingProgressEntriesTable(attachedDatabase, alias);
  }
}

class CookingProgressRow extends DataClass implements Insertable<CookingProgressRow> {
  final String ownerId;
  final String recipeId;
  final String progress;
  final DateTime updatedAt;
  const CookingProgressRow({
    required this.ownerId,
    required this.recipeId,
    required this.progress,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['recipe_id'] = Variable<String>(recipeId);
    map['progress'] = Variable<String>(progress);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CookingProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return CookingProgressEntriesCompanion(
      ownerId: Value(ownerId),
      recipeId: Value(recipeId),
      progress: Value(progress),
      updatedAt: Value(updatedAt),
    );
  }

  factory CookingProgressRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CookingProgressRow(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      recipeId: serializer.fromJson<String>(json['recipeId']),
      progress: serializer.fromJson<String>(json['progress']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'recipeId': serializer.toJson<String>(recipeId),
      'progress': serializer.toJson<String>(progress),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CookingProgressRow copyWith({
    String? ownerId,
    String? recipeId,
    String? progress,
    DateTime? updatedAt,
  }) => CookingProgressRow(
    ownerId: ownerId ?? this.ownerId,
    recipeId: recipeId ?? this.recipeId,
    progress: progress ?? this.progress,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CookingProgressRow copyWithCompanion(CookingProgressEntriesCompanion data) {
    return CookingProgressRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      progress: data.progress.present ? data.progress.value : this.progress,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CookingProgressRow(')
          ..write('ownerId: $ownerId, ')
          ..write('recipeId: $recipeId, ')
          ..write('progress: $progress, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, recipeId, progress, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CookingProgressRow &&
          other.ownerId == this.ownerId &&
          other.recipeId == this.recipeId &&
          other.progress == this.progress &&
          other.updatedAt == this.updatedAt);
}

class CookingProgressEntriesCompanion extends UpdateCompanion<CookingProgressRow> {
  final Value<String> ownerId;
  final Value<String> recipeId;
  final Value<String> progress;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CookingProgressEntriesCompanion({
    this.ownerId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.progress = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CookingProgressEntriesCompanion.insert({
    required String ownerId,
    required String recipeId,
    required String progress,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       recipeId = Value(recipeId),
       progress = Value(progress),
       updatedAt = Value(updatedAt);
  static Insertable<CookingProgressRow> custom({
    Expression<String>? ownerId,
    Expression<String>? recipeId,
    Expression<String>? progress,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (progress != null) 'progress': progress,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CookingProgressEntriesCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? recipeId,
    Value<String>? progress,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CookingProgressEntriesCompanion(
      ownerId: ownerId ?? this.ownerId,
      recipeId: recipeId ?? this.recipeId,
      progress: progress ?? this.progress,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (progress.present) {
      map['progress'] = Variable<String>(progress.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CookingProgressEntriesCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('recipeId: $recipeId, ')
          ..write('progress: $progress, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookRecipesTable extends BookRecipes with TableInfo<$BookRecipesTable, BookRecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookRecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, detail, form, sourceId, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookRecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta, detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('form')) {
      context.handle(_formMeta, form.isAcceptableOrUnknown(data['form']!, _formMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookRecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookRecipeRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      form: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}form']),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BookRecipesTable createAlias(String alias) {
    return $BookRecipesTable(attachedDatabase, alias);
  }
}

class BookRecipeRow extends DataClass implements Insertable<BookRecipeRow> {
  final String id;
  final String detail;
  final String? form;
  final String? sourceId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BookRecipeRow({
    required this.id,
    required this.detail,
    this.form,
    this.sourceId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['detail'] = Variable<String>(detail);
    if (!nullToAbsent || form != null) {
      map['form'] = Variable<String>(form);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BookRecipesCompanion toCompanion(bool nullToAbsent) {
    return BookRecipesCompanion(
      id: Value(id),
      detail: Value(detail),
      form: form == null && nullToAbsent ? const Value.absent() : Value(form),
      sourceId: sourceId == null && nullToAbsent ? const Value.absent() : Value(sourceId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookRecipeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookRecipeRow(
      id: serializer.fromJson<String>(json['id']),
      detail: serializer.fromJson<String>(json['detail']),
      form: serializer.fromJson<String?>(json['form']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'detail': serializer.toJson<String>(detail),
      'form': serializer.toJson<String?>(form),
      'sourceId': serializer.toJson<String?>(sourceId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BookRecipeRow copyWith({
    String? id,
    String? detail,
    Value<String?> form = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BookRecipeRow(
    id: id ?? this.id,
    detail: detail ?? this.detail,
    form: form.present ? form.value : this.form,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookRecipeRow copyWithCompanion(BookRecipesCompanion data) {
    return BookRecipeRow(
      id: data.id.present ? data.id.value : this.id,
      detail: data.detail.present ? data.detail.value : this.detail,
      form: data.form.present ? data.form.value : this.form,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookRecipeRow(')
          ..write('id: $id, ')
          ..write('detail: $detail, ')
          ..write('form: $form, ')
          ..write('sourceId: $sourceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, detail, form, sourceId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookRecipeRow &&
          other.id == this.id &&
          other.detail == this.detail &&
          other.form == this.form &&
          other.sourceId == this.sourceId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BookRecipesCompanion extends UpdateCompanion<BookRecipeRow> {
  final Value<String> id;
  final Value<String> detail;
  final Value<String?> form;
  final Value<String?> sourceId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BookRecipesCompanion({
    this.id = const Value.absent(),
    this.detail = const Value.absent(),
    this.form = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookRecipesCompanion.insert({
    required String id,
    required String detail,
    this.form = const Value.absent(),
    this.sourceId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       detail = Value(detail),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BookRecipeRow> custom({
    Expression<String>? id,
    Expression<String>? detail,
    Expression<String>? form,
    Expression<String>? sourceId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (detail != null) 'detail': detail,
      if (form != null) 'form': form,
      if (sourceId != null) 'source_id': sourceId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookRecipesCompanion copyWith({
    Value<String>? id,
    Value<String>? detail,
    Value<String?>? form,
    Value<String?>? sourceId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BookRecipesCompanion(
      id: id ?? this.id,
      detail: detail ?? this.detail,
      form: form ?? this.form,
      sourceId: sourceId ?? this.sourceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookRecipesCompanion(')
          ..write('id: $id, ')
          ..write('detail: $detail, ')
          ..write('form: $form, ')
          ..write('sourceId: $sourceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final $SyncOpsTable syncOps = $SyncOpsTable(this);
  late final $OfflineRecipesTable offlineRecipes = $OfflineRecipesTable(this);
  late final $CookingProgressEntriesTable cookingProgressEntries = $CookingProgressEntriesTable(
    this,
  );
  late final $BookRecipesTable bookRecipes = $BookRecipesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    drafts,
    syncOps,
    offlineRecipes,
    cookingProgressEntries,
    bookRecipes,
  ];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  required String localId,
  required String ownerId,
  Value<String?> serverId,
  required String form,
  Value<String?> base,
  Value<int> localRevision,
  Value<int> syncedRevision,
  Value<int?> conflictVersion,
  Value<String?> syncError,
  Value<bool> publishRequested,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<String> localId,
  Value<String> ownerId,
  Value<String?> serverId,
  Value<String> form,
  Value<String?> base,
  Value<int> localRevision,
  Value<int> syncedRevision,
  Value<int?> conflictVersion,
  Value<String?> syncError,
  Value<bool> publishRequested,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$DraftsTableFilterComposer extends Composer<_$LocalDatabase, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision =>
      $composableBuilder(column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncedRevision =>
      $composableBuilder(column: $table.syncedRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get conflictVersion => $composableBuilder(
    column: $table.conflictVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get publishRequested => $composableBuilder(
    column: $table.publishRequested,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$DraftsTableOrderingComposer extends Composer<_$LocalDatabase, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get conflictVersion => $composableBuilder(
    column: $table.conflictVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get publishRequested => $composableBuilder(
    column: $table.publishRequested,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$DraftsTableAnnotationComposer extends Composer<_$LocalDatabase, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<int> get localRevision =>
      $composableBuilder(column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<int> get syncedRevision =>
      $composableBuilder(column: $table.syncedRevision, builder: (column) => column);

  GeneratedColumn<int> get conflictVersion =>
      $composableBuilder(column: $table.conflictVersion, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);

  GeneratedColumn<bool> get publishRequested =>
      $composableBuilder(column: $table.publishRequested, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $DraftsTable,
          DraftRow,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (DraftRow, BaseReferences<_$LocalDatabase, $DraftsTable, DraftRow>),
          DraftRow,
          PrefetchHooks Function()
        > {
  $$DraftsTableTableManager(_$LocalDatabase db, $DraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> localId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> form = const Value.absent(),
                Value<String?> base = const Value.absent(),
                Value<int> localRevision = const Value.absent(),
                Value<int> syncedRevision = const Value.absent(),
                Value<int?> conflictVersion = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<bool> publishRequested = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                localId: localId,
                ownerId: ownerId,
                serverId: serverId,
                form: form,
                base: base,
                localRevision: localRevision,
                syncedRevision: syncedRevision,
                conflictVersion: conflictVersion,
                syncError: syncError,
                publishRequested: publishRequested,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String localId,
                required String ownerId,
                Value<String?> serverId = const Value.absent(),
                required String form,
                Value<String?> base = const Value.absent(),
                Value<int> localRevision = const Value.absent(),
                Value<int> syncedRevision = const Value.absent(),
                Value<int?> conflictVersion = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<bool> publishRequested = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                localId: localId,
                ownerId: ownerId,
                serverId: serverId,
                form: form,
                base: base,
                localRevision: localRevision,
                syncedRevision: syncedRevision,
                conflictVersion: conflictVersion,
                syncError: syncError,
                publishRequested: publishRequested,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, DraftRow>(table),
                  BaseReferences<_$LocalDatabase, $DraftsTable, DraftRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $DraftsTable,
      DraftRow,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (DraftRow, BaseReferences<_$LocalDatabase, $DraftsTable, DraftRow>),
      DraftRow,
      PrefetchHooks Function()
    >;
typedef $$SyncOpsTableCreateCompanionBuilder = SyncOpsCompanion Function({
  Value<int> id,
  required String draftId,
  required SyncKind kind,
  Value<String?> serverId,
  Value<int> attempts,
  required DateTime createdAt,
});
typedef $$SyncOpsTableUpdateCompanionBuilder = SyncOpsCompanion Function({
  Value<int> id,
  Value<String> draftId,
  Value<SyncKind> kind,
  Value<String?> serverId,
  Value<int> attempts,
  Value<DateTime> createdAt,
});

class $$SyncOpsTableFilterComposer extends Composer<_$LocalDatabase, $SyncOpsTable> {
  $$SyncOpsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get draftId =>
      $composableBuilder(column: $table.draftId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncKind, SyncKind, String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncOpsTableOrderingComposer extends Composer<_$LocalDatabase, $SyncOpsTable> {
  $$SyncOpsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get draftId =>
      $composableBuilder(column: $table.draftId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncOpsTableAnnotationComposer extends Composer<_$LocalDatabase, $SyncOpsTable> {
  $$SyncOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get draftId =>
      $composableBuilder(column: $table.draftId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOpsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SyncOpsTable,
          SyncOpRow,
          $$SyncOpsTableFilterComposer,
          $$SyncOpsTableOrderingComposer,
          $$SyncOpsTableAnnotationComposer,
          $$SyncOpsTableCreateCompanionBuilder,
          $$SyncOpsTableUpdateCompanionBuilder,
          (SyncOpRow, BaseReferences<_$LocalDatabase, $SyncOpsTable, SyncOpRow>),
          SyncOpRow,
          PrefetchHooks Function()
        > {
  $$SyncOpsTableTableManager(_$LocalDatabase db, $SyncOpsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<SyncKind> kind = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncOpsCompanion(
                id: id,
                draftId: draftId,
                kind: kind,
                serverId: serverId,
                attempts: attempts,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String draftId,
                required SyncKind kind,
                Value<String?> serverId = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                required DateTime createdAt,
              }) => SyncOpsCompanion.insert(
                id: id,
                draftId: draftId,
                kind: kind,
                serverId: serverId,
                attempts: attempts,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOpsTable, SyncOpRow>(table),
                  BaseReferences<_$LocalDatabase, $SyncOpsTable, SyncOpRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SyncOpsTable,
      SyncOpRow,
      $$SyncOpsTableFilterComposer,
      $$SyncOpsTableOrderingComposer,
      $$SyncOpsTableAnnotationComposer,
      $$SyncOpsTableCreateCompanionBuilder,
      $$SyncOpsTableUpdateCompanionBuilder,
      (SyncOpRow, BaseReferences<_$LocalDatabase, $SyncOpsTable, SyncOpRow>),
      SyncOpRow,
      PrefetchHooks Function()
    >;
typedef $$OfflineRecipesTableCreateCompanionBuilder = OfflineRecipesCompanion Function({
  required String ownerId,
  required String recipeId,
  required String detail,
  required DateTime storedAt,
  Value<int> rowid,
});
typedef $$OfflineRecipesTableUpdateCompanionBuilder = OfflineRecipesCompanion Function({
  Value<String> ownerId,
  Value<String> recipeId,
  Value<String> detail,
  Value<DateTime> storedAt,
  Value<int> rowid,
});

class $$OfflineRecipesTableFilterComposer extends Composer<_$LocalDatabase, $OfflineRecipesTable> {
  $$OfflineRecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => ColumnFilters(column));
}

class $$OfflineRecipesTableOrderingComposer
    extends Composer<_$LocalDatabase, $OfflineRecipesTable> {
  $$OfflineRecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => ColumnOrderings(column));
}

class $$OfflineRecipesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $OfflineRecipesTable> {
  $$OfflineRecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<DateTime> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => column);
}

class $$OfflineRecipesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OfflineRecipesTable,
          OfflineRecipeRow,
          $$OfflineRecipesTableFilterComposer,
          $$OfflineRecipesTableOrderingComposer,
          $$OfflineRecipesTableAnnotationComposer,
          $$OfflineRecipesTableCreateCompanionBuilder,
          $$OfflineRecipesTableUpdateCompanionBuilder,
          (
            OfflineRecipeRow,
            BaseReferences<_$LocalDatabase, $OfflineRecipesTable, OfflineRecipeRow>,
          ),
          OfflineRecipeRow,
          PrefetchHooks Function()
        > {
  $$OfflineRecipesTableTableManager(_$LocalDatabase db, $OfflineRecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineRecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineRecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineRecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> recipeId = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<DateTime> storedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineRecipesCompanion(
                ownerId: ownerId,
                recipeId: recipeId,
                detail: detail,
                storedAt: storedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String recipeId,
                required String detail,
                required DateTime storedAt,
                Value<int> rowid = const Value.absent(),
              }) => OfflineRecipesCompanion.insert(
                ownerId: ownerId,
                recipeId: recipeId,
                detail: detail,
                storedAt: storedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineRecipesTable, OfflineRecipeRow>(table),
                  BaseReferences<_$LocalDatabase, $OfflineRecipesTable, OfflineRecipeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineRecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OfflineRecipesTable,
      OfflineRecipeRow,
      $$OfflineRecipesTableFilterComposer,
      $$OfflineRecipesTableOrderingComposer,
      $$OfflineRecipesTableAnnotationComposer,
      $$OfflineRecipesTableCreateCompanionBuilder,
      $$OfflineRecipesTableUpdateCompanionBuilder,
      (OfflineRecipeRow, BaseReferences<_$LocalDatabase, $OfflineRecipesTable, OfflineRecipeRow>),
      OfflineRecipeRow,
      PrefetchHooks Function()
    >;
typedef $$CookingProgressEntriesTableCreateCompanionBuilder =
    CookingProgressEntriesCompanion Function({
      required String ownerId,
      required String recipeId,
      required String progress,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CookingProgressEntriesTableUpdateCompanionBuilder =
    CookingProgressEntriesCompanion Function({
      Value<String> ownerId,
      Value<String> recipeId,
      Value<String> progress,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CookingProgressEntriesTableFilterComposer
    extends Composer<_$LocalDatabase, $CookingProgressEntriesTable> {
  $$CookingProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CookingProgressEntriesTableOrderingComposer
    extends Composer<_$LocalDatabase, $CookingProgressEntriesTable> {
  $$CookingProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CookingProgressEntriesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CookingProgressEntriesTable> {
  $$CookingProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<String> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CookingProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CookingProgressEntriesTable,
          CookingProgressRow,
          $$CookingProgressEntriesTableFilterComposer,
          $$CookingProgressEntriesTableOrderingComposer,
          $$CookingProgressEntriesTableAnnotationComposer,
          $$CookingProgressEntriesTableCreateCompanionBuilder,
          $$CookingProgressEntriesTableUpdateCompanionBuilder,
          (
            CookingProgressRow,
            BaseReferences<_$LocalDatabase, $CookingProgressEntriesTable, CookingProgressRow>,
          ),
          CookingProgressRow,
          PrefetchHooks Function()
        > {
  $$CookingProgressEntriesTableTableManager(_$LocalDatabase db, $CookingProgressEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CookingProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CookingProgressEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CookingProgressEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> recipeId = const Value.absent(),
                Value<String> progress = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CookingProgressEntriesCompanion(
                ownerId: ownerId,
                recipeId: recipeId,
                progress: progress,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String recipeId,
                required String progress,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CookingProgressEntriesCompanion.insert(
                ownerId: ownerId,
                recipeId: recipeId,
                progress: progress,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CookingProgressEntriesTable, CookingProgressRow>(table),
                  BaseReferences<_$LocalDatabase, $CookingProgressEntriesTable, CookingProgressRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CookingProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CookingProgressEntriesTable,
      CookingProgressRow,
      $$CookingProgressEntriesTableFilterComposer,
      $$CookingProgressEntriesTableOrderingComposer,
      $$CookingProgressEntriesTableAnnotationComposer,
      $$CookingProgressEntriesTableCreateCompanionBuilder,
      $$CookingProgressEntriesTableUpdateCompanionBuilder,
      (
        CookingProgressRow,
        BaseReferences<_$LocalDatabase, $CookingProgressEntriesTable, CookingProgressRow>,
      ),
      CookingProgressRow,
      PrefetchHooks Function()
    >;
typedef $$BookRecipesTableCreateCompanionBuilder = BookRecipesCompanion Function({
  required String id,
  required String detail,
  Value<String?> form,
  Value<String?> sourceId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$BookRecipesTableUpdateCompanionBuilder = BookRecipesCompanion Function({
  Value<String> id,
  Value<String> detail,
  Value<String?> form,
  Value<String?> sourceId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$BookRecipesTableFilterComposer extends Composer<_$LocalDatabase, $BookRecipesTable> {
  $$BookRecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$BookRecipesTableOrderingComposer extends Composer<_$LocalDatabase, $BookRecipesTable> {
  $$BookRecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BookRecipesTableAnnotationComposer extends Composer<_$LocalDatabase, $BookRecipesTable> {
  $$BookRecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BookRecipesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $BookRecipesTable,
          BookRecipeRow,
          $$BookRecipesTableFilterComposer,
          $$BookRecipesTableOrderingComposer,
          $$BookRecipesTableAnnotationComposer,
          $$BookRecipesTableCreateCompanionBuilder,
          $$BookRecipesTableUpdateCompanionBuilder,
          (BookRecipeRow, BaseReferences<_$LocalDatabase, $BookRecipesTable, BookRecipeRow>),
          BookRecipeRow,
          PrefetchHooks Function()
        > {
  $$BookRecipesTableTableManager(_$LocalDatabase db, $BookRecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BookRecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BookRecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookRecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<String?> form = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookRecipesCompanion(
                id: id,
                detail: detail,
                form: form,
                sourceId: sourceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String detail,
                Value<String?> form = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BookRecipesCompanion.insert(
                id: id,
                detail: detail,
                form: form,
                sourceId: sourceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookRecipesTable, BookRecipeRow>(table),
                  BaseReferences<_$LocalDatabase, $BookRecipesTable, BookRecipeRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookRecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $BookRecipesTable,
      BookRecipeRow,
      $$BookRecipesTableFilterComposer,
      $$BookRecipesTableOrderingComposer,
      $$BookRecipesTableAnnotationComposer,
      $$BookRecipesTableCreateCompanionBuilder,
      $$BookRecipesTableUpdateCompanionBuilder,
      (BookRecipeRow, BaseReferences<_$LocalDatabase, $BookRecipesTable, BookRecipeRow>),
      BookRecipeRow,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$DraftsTableTableManager get drafts => $$DraftsTableTableManager(_db, _db.drafts);
  $$SyncOpsTableTableManager get syncOps => $$SyncOpsTableTableManager(_db, _db.syncOps);
  $$OfflineRecipesTableTableManager get offlineRecipes =>
      $$OfflineRecipesTableTableManager(_db, _db.offlineRecipes);
  $$CookingProgressEntriesTableTableManager get cookingProgressEntries =>
      $$CookingProgressEntriesTableTableManager(_db, _db.cookingProgressEntries);
  $$BookRecipesTableTableManager get bookRecipes =>
      $$BookRecipesTableTableManager(_db, _db.bookRecipes);
}
