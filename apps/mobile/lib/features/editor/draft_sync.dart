import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';
import 'draft.dart';
import 'draft_store.dart';
import 'recipe_in.dart';
import 'recipe_remote.dart';

final draftSyncProvider = Provider<DraftSync>((ref) {
  final sync = DraftSync(ref.watch(draftStoreProvider), ref.watch(recipeRemoteProvider));
  ref.onDispose(sync.dispose);
  return sync;
});

/// Sends the sync queue to the API, oldest op first.
///
/// Call [kick] after a local write; it waits [debounce] so a burst of typing becomes one save.
/// When the network is down the op stays queued and the queue retries with backoff
/// (5 s, 15 s, 1 min, then every 2 min). A conflict or a rejection is stored on the draft and
/// its ops are dropped until the user acts.
class DraftSync {
  DraftSync(this._store, this._remote, {this.debounce = const Duration(seconds: 1)});

  final DraftStore _store;
  final RecipeRemote _remote;
  final Duration debounce;

  static const _backoff = [
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(minutes: 1),
    Duration(minutes: 2),
  ];

  Timer? _timer;
  Future<void>? _running;
  int _failures = 0;
  bool _disposed = false;
  int _tmp = 0;

  /// Schedules a run after [debounce] (or [delay]), replacing any scheduled one.
  void kick({Duration? delay}) {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(delay ?? debounce, () => unawaited(run()));
  }

  /// Processes the queue now. Concurrent calls share one run.
  Future<void> run() async {
    if (_disposed) return;
    final running = _running;
    if (running != null) return running;
    final run = _drain();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }

  Future<void> _drain() async {
    while (!_disposed) {
      final op = await _store.nextOp();
      if (op == null) {
        _failures = 0;
        return;
      }
      try {
        await _process(op);
        _failures = 0;
      } on SyncOffline {
        await _store.bumpAttempts(op);
        kick(delay: _backoff[_failures.clamp(0, _backoff.length - 1)]);
        _failures++;
        return;
      } on SyncUnauthorized {
        // Kept until the next sign-in kicks the queue again.
        return;
      } on SyncConflict catch (c) {
        final draft = await _store.get(op.draftId);
        await _store.markConflict(
          op.draftId,
          c.currentVersion < 0 ? (draft?.base?.version ?? 0) + 1 : c.currentVersion,
        );
      } on SyncRejected catch (r) {
        if (op.kind == SyncKind.delete) {
          await _store.completeOp(op.id); // Already gone on the server.
        } else {
          // A 422 on publish means required parts are missing (no ingredients or steps).
          final notReady = op.kind == SyncKind.publish && r.code == 'validation_error';
          await _store.markFailed(op.draftId, notReady ? 'not_ready' : r.code);
        }
      } catch (_) {
        await _store.bumpAttempts(op);
        kick(delay: _backoff.last);
        return;
      }
    }
  }

  Future<void> _process(SyncOpRow op) async {
    switch (op.kind) {
      case SyncKind.delete:
        await _remote.delete(op.serverId!);
        await _store.completeOp(op.id);
      case SyncKind.save:
        await _save(op);
      case SyncKind.publish:
        await _publish(op);
    }
  }

  Future<void> _save(SyncOpRow op) async {
    final draft = await _store.get(op.draftId);
    if (draft == null) return _store.completeOp(op.id);
    final revision = draft.localRevision;
    final body = await _body(draft);
    final ServerRecipe saved;
    if (draft.serverId == null) {
      saved = await _remote.create(body);
      if (await _store.get(draft.localId) == null) {
        // Deleted on the device while the create was in flight.
        await _remote.delete(saved.id);
        return _store.completeOp(op.id);
      }
    } else {
      saved = await _remote.replace(draft.serverId!, draft.base!.version, body);
    }
    await _store.completeOp(op.id);
    await _store.markSaved(draft.localId, serverId: saved.id, base: saved.base, revision: revision);
  }

  Future<void> _publish(SyncOpRow op) async {
    final draft = await _store.get(op.draftId);
    if (draft == null || draft.serverId == null || draft.base == null) {
      return _store.completeOp(op.id);
    }
    final published = await _remote.publish(draft.serverId!, draft.base!.version);
    await _store.completeOp(op.id);
    await _store.markPublished(draft.localId, published.base);
  }

  Future<Map<String, Object?>> _body(Draft draft) async {
    final form = draft.form;
    final parsed = form.ingredients.trim().isEmpty
        ? const <ParsedLine>[]
        : await _remote.parseIngredients(
            form.ingredients.length > 20000
                ? form.ingredients.substring(0, 20000)
                : form.ingredients,
          );
    final detected = <String, List<int>>{};
    for (final text in stepsNeedingTimers(form, draft.base).take(60)) {
      detected[text] = await _remote.detectTimers(text);
    }
    return buildRecipeIn(
      form: form,
      base: draft.base,
      parsed: parsed,
      detected: detected,
      tmpId: () =>
          'tmp_m${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}_${(_tmp++).toRadixString(36)}',
    );
  }
}
