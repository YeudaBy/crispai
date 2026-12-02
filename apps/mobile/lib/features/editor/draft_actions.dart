import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'draft.dart';
import 'draft_store.dart';
import 'draft_sync.dart';
import 'recipe_remote.dart';

final draftActionsProvider = Provider<DraftActions>(
  (ref) => DraftActions(
    ref.watch(draftStoreProvider),
    ref.watch(draftSyncProvider),
    ref.watch(recipeRemoteProvider),
  ),
);

/// What the editor screens do. Every write goes to the local store first and then kicks the
/// sync queue, so the editor never waits for the network.
class DraftActions {
  DraftActions(this._store, this._sync, this._remote);

  final DraftStore _store;
  final DraftSync _sync;
  final RecipeRemote _remote;

  Future<Draft> create(String ownerId, {String language = 'he'}) async {
    final draft = await _store.create(
      ownerId: ownerId,
      form: DraftForm(language: language),
    );
    _sync.kick();
    return draft;
  }

  /// The local draft for a server recipe, fetching it the first time. A local copy with no
  /// unsent edits is refreshed from the server when the network allows. Throws a
  /// [SyncFailure] when there is no local copy and the server cannot be reached.
  Future<Draft> openServerRecipe(String ownerId, String serverId) async {
    final existing = await _store.byServerId(ownerId, serverId);
    if (existing != null) {
      if (existing.state == SyncState.synced) {
        try {
          final fresh = await _remote.fetch(serverId);
          await _store.replaceFromServer(existing.localId, fresh.form, fresh.base);
        } on SyncFailure {
          // Offline: edit the local copy.
        }
      }
      return (await _store.get(existing.localId))!;
    }
    final server = await _remote.fetch(serverId);
    return _store.create(
      ownerId: ownerId,
      form: server.form,
      serverId: server.id,
      base: server.base,
    );
  }

  Future<void> edit(String localId, DraftForm form) async {
    await _store.edit(localId, form);
    _sync.kick();
  }

  /// Queues publishing and tries to send it right away.
  Future<void> publish(String localId) async {
    await _store.requestPublish(localId);
    await _sync.run();
  }

  Future<void> delete(String localId) async {
    await _store.delete(localId);
    _sync.kick();
  }

  /// Conflict: overwrite the server copy with the local text.
  Future<void> keepMine(String localId) async {
    await _store.keepMine(localId);
    await _sync.run();
  }

  /// Conflict: drop local edits and load the server copy. Returns the new form.
  Future<DraftForm?> loadTheirs(String localId) async {
    final draft = await _store.get(localId);
    if (draft?.serverId == null) return null;
    final server = await _remote.fetch(draft!.serverId!);
    await _store.replaceFromServer(localId, server.form, server.base);
    return server.form;
  }

  /// Sends anything still queued (after a sign-in or app start).
  void resume() => _sync.kick(delay: Duration.zero);
}
