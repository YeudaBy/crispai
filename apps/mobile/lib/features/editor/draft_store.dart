import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';
import 'draft.dart';

final draftStoreProvider = Provider<DraftStore>(
  (ref) => DraftStore(ref.watch(localDatabaseProvider)),
);

/// Local drafts and the sync queue. Every write lands here first, so editing works offline;
/// `DraftSync` sends the queue to the API when it can.
class DraftStore {
  DraftStore(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final LocalDatabase _db;
  final DateTime Function() _now;

  // ── Reads ────────────────────────────────────────────────────────────

  /// The signed-in user's drafts, most recently edited first.
  Stream<List<Draft>> watchAll(String ownerId) {
    final query = _db.select(_db.drafts)
      ..where((d) => d.ownerId.equals(ownerId))
      ..orderBy([(d) => OrderingTerm.desc(d.updatedAt)]);
    return query.watch().map((rows) => rows.map(_fromRow).toList());
  }

  /// [watchAll] once.
  Future<List<Draft>> list(String ownerId) =>
      (_db.select(_db.drafts)
            ..where((d) => d.ownerId.equals(ownerId))
            ..orderBy([(d) => OrderingTerm.desc(d.updatedAt)]))
          .get()
          .then((rows) => rows.map(_fromRow).toList());

  Stream<Draft?> watch(String localId) => (_db.select(
    _db.drafts,
  )..where((d) => d.localId.equals(localId))).watchSingleOrNull().map(_fromNullableRow);

  Future<Draft?> get(String localId) => (_db.select(
    _db.drafts,
  )..where((d) => d.localId.equals(localId))).getSingleOrNull().then(_fromNullableRow);

  Future<Draft?> byServerId(String ownerId, String serverId) =>
      (_db.select(_db.drafts)
            ..where((d) => d.ownerId.equals(ownerId) & d.serverId.equals(serverId))
            ..limit(1))
          .getSingleOrNull()
          .then(_fromNullableRow);

  Future<List<SyncOpRow>> pendingOps() =>
      (_db.select(_db.syncOps)..orderBy([(o) => OrderingTerm.asc(o.id)])).get();

  // ── Editor writes ────────────────────────────────────────────────────

  /// A new draft. Without a [serverId] it is queued for creation on the server.
  Future<Draft> create({
    required String ownerId,
    required DraftForm form,
    String? serverId,
    DraftBase? base,
  }) async {
    final localId = newLocalId();
    await _db.transaction(() async {
      await _db
          .into(_db.drafts)
          .insert(
            DraftsCompanion.insert(
              localId: localId,
              ownerId: ownerId,
              serverId: Value(serverId),
              form: jsonEncode(form.toJson()),
              base: Value(base == null ? null : jsonEncode(base.toJson())),
              updatedAt: _now(),
            ),
          );
      if (serverId == null) await _enqueue(localId, SyncKind.save);
    });
    return (await get(localId))!;
  }

  /// Stores an edit and queues it for the server.
  Future<void> edit(String localId, DraftForm form) => _db.transaction(() async {
    final draft = await get(localId);
    if (draft == null || draft.form == form) return;
    await _update(
      localId,
      DraftsCompanion(
        form: Value(jsonEncode(form.toJson())),
        localRevision: Value(draft.localRevision + 1),
        syncError: const Value(null),
        updatedAt: Value(_now()),
      ),
    );
    if (draft.conflictVersion == null) await _enqueue(localId, SyncKind.save);
  });

  Future<void> requestPublish(String localId) => _db.transaction(() async {
    final draft = await get(localId);
    if (draft == null) return;
    await _update(
      localId,
      const DraftsCompanion(publishRequested: Value(true), syncError: Value(null)),
    );
    if (draft.syncError != null) await _enqueue(localId, SyncKind.save);
    if (draft.conflictVersion == null) await _enqueue(localId, SyncKind.publish);
  });

  /// Removes the local copy. A draft that reached the server is deleted there too.
  Future<void> delete(String localId) => _db.transaction(() async {
    final draft = await get(localId);
    if (draft == null) return;
    await _dropOps(localId);
    await (_db.delete(_db.drafts)..where((d) => d.localId.equals(localId))).go();
    if (draft.serverId != null && !draft.published) {
      await _db
          .into(_db.syncOps)
          .insert(
            SyncOpsCompanion.insert(
              draftId: localId,
              kind: SyncKind.delete,
              serverId: Value(draft.serverId),
              createdAt: _now(),
            ),
          );
    }
  });

  /// Conflict: keep the local text and overwrite the server copy on the next save.
  Future<void> keepMine(String localId) => _db.transaction(() async {
    final draft = await get(localId);
    final version = draft?.conflictVersion;
    if (draft == null || version == null) return;
    await _update(
      localId,
      DraftsCompanion(
        base: Value(
          jsonEncode(
            (draft.base ?? DraftBase(version: version)).copyWith(version: version).toJson(),
          ),
        ),
        conflictVersion: const Value(null),
      ),
    );
    await _enqueue(localId, SyncKind.save);
    if (draft.publishRequested) await _enqueue(localId, SyncKind.publish);
  });

  /// Conflict: drop local edits and take the server copy.
  Future<void> replaceFromServer(String localId, DraftForm form, DraftBase base) =>
      _db.transaction(() async {
        final draft = await get(localId);
        if (draft == null) return;
        await _dropOps(localId);
        await _update(
          localId,
          DraftsCompanion(
            form: Value(jsonEncode(form.toJson())),
            base: Value(jsonEncode(base.toJson())),
            syncedRevision: Value(draft.localRevision),
            conflictVersion: const Value(null),
            syncError: const Value(null),
            publishRequested: const Value(false),
            updatedAt: Value(_now()),
          ),
        );
      });

  // ── Sync bookkeeping (used by DraftSync) ─────────────────────────────

  Future<SyncOpRow?> nextOp() =>
      (_db.select(_db.syncOps)
            ..orderBy([(o) => OrderingTerm.asc(o.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> completeOp(int id) => (_db.delete(_db.syncOps)..where((o) => o.id.equals(id))).go();

  Future<void> bumpAttempts(SyncOpRow op) => (_db.update(
    _db.syncOps,
  )..where((o) => o.id.equals(op.id))).write(SyncOpsCompanion(attempts: Value(op.attempts + 1)));

  /// The server accepted the draft as of [revision].
  Future<void> markSaved(
    String localId, {
    required String serverId,
    required DraftBase base,
    required int revision,
  }) => _db.transaction(() async {
    await _update(
      localId,
      DraftsCompanion(
        serverId: Value(serverId),
        base: Value(jsonEncode(base.toJson())),
        syncedRevision: Value(revision),
        syncError: const Value(null),
      ),
    );
    final draft = await get(localId);
    if (draft != null && draft.localRevision != revision) await _enqueue(localId, SyncKind.save);
  });

  /// Published with nothing left to send: the local copy is no longer needed.
  Future<void> markPublished(String localId, DraftBase base) => _db.transaction(() async {
    final draft = await get(localId);
    if (draft == null) return;
    if (draft.localRevision == draft.syncedRevision) {
      await (_db.delete(_db.drafts)..where((d) => d.localId.equals(localId))).go();
      return;
    }
    await _update(
      localId,
      DraftsCompanion(base: Value(jsonEncode(base.toJson())), publishRequested: const Value(false)),
    );
  });

  Future<void> markConflict(String localId, int serverVersion) => _db.transaction(() async {
    await _dropOps(localId);
    await _update(localId, DraftsCompanion(conflictVersion: Value(serverVersion)));
  });

  /// The server rejected the draft. Its queued ops are dropped; the next edit retries.
  Future<void> markFailed(String localId, String code) => _db.transaction(() async {
    await _dropOps(localId);
    await _update(
      localId,
      DraftsCompanion(syncError: Value(code), publishRequested: const Value(false)),
    );
  });

  // ── Internals ────────────────────────────────────────────────────────

  Future<void> _update(String localId, DraftsCompanion values) =>
      (_db.update(_db.drafts)..where((d) => d.localId.equals(localId))).write(values);

  Future<void> _dropOps(String localId) => (_db.delete(
    _db.syncOps,
  )..where((o) => o.draftId.equals(localId) & o.kind.equalsValue(SyncKind.delete).not())).go();

  /// Queues [kind] unless the newest op for the draft is already the same kind: a `save` reads
  /// the draft when it runs, so one queued save covers any number of edits.
  Future<void> _enqueue(String localId, SyncKind kind) async {
    final last =
        await (_db.select(_db.syncOps)
              ..where((o) => o.draftId.equals(localId))
              ..orderBy([(o) => OrderingTerm.desc(o.id)])
              ..limit(1))
            .getSingleOrNull();
    if (last?.kind == kind) return;
    await _db
        .into(_db.syncOps)
        .insert(SyncOpsCompanion.insert(draftId: localId, kind: kind, createdAt: _now()));
  }

  Draft? _fromNullableRow(DraftRow? row) => row == null ? null : _fromRow(row);

  Draft _fromRow(DraftRow row) => Draft(
    localId: row.localId,
    ownerId: row.ownerId,
    serverId: row.serverId,
    form: DraftForm.fromJson((jsonDecode(row.form) as Map).cast<String, Object?>()),
    base: row.base == null
        ? null
        : DraftBase.fromJson((jsonDecode(row.base!) as Map).cast<String, Object?>()),
    localRevision: row.localRevision,
    syncedRevision: row.syncedRevision,
    conflictVersion: row.conflictVersion,
    syncError: row.syncError,
    publishRequested: row.publishRequested,
    updatedAt: row.updatedAt,
  );
}
