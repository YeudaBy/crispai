import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../../core/local_db.dart';
import '../auth/session.dart';
import '../library/offline_library.dart';

final accountDeletionProvider = Provider<AccountDeletion>(AccountDeletion.new);

/// Deletes the signed-in account (Play requires this inside the app), then forgets it here.
class AccountDeletion {
  AccountDeletion(this._ref);

  final Ref _ref;

  /// Throws if the server refuses or can't be reached. Nothing on the device changes then,
  /// so the person is still signed in and can try again.
  Future<void> deleteMine(String ownerId) async {
    await _ref.read(apiProvider).getMeApi().meDelete();
    await _forgetOnDevice(ownerId);
    await _ref.read(tokenStoreProvider).clear();
    _ref.invalidate(sessionProvider);
  }

  /// Removes what this account kept on the device. Other accounts used here keep theirs.
  Future<void> _forgetOnDevice(String ownerId) async {
    final library = _ref.read(offlineLibraryProvider);
    for (final recipe in await library.all(ownerId)) {
      await library.remove(ownerId, recipe.id);
    }
    final db = _ref.read(localDatabaseProvider);
    await db.transaction(() async {
      final drafts = db.selectOnly(db.drafts)
        ..addColumns([db.drafts.localId])
        ..where(db.drafts.ownerId.equals(ownerId));
      await (db.delete(db.syncOps)..where((o) => o.draftId.isInQuery(drafts))).go();
      await (db.delete(db.drafts)..where((d) => d.ownerId.equals(ownerId))).go();
      await (db.delete(db.cookingProgressEntries)..where((c) => c.ownerId.equals(ownerId))).go();
    });
  }
}
