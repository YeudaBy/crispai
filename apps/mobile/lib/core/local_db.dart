import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'local_db.g.dart';

/// The on-device database (Drift over SQLite). Holds offline recipe drafts and the queue of
/// changes waiting to be sent to the API. Never holds tokens (those live in secure storage).
///
/// Regenerate `local_db.g.dart` after changing a table:
/// `dart run build_runner build --delete-conflicting-outputs`, then add a migration step below.

/// One offline draft. `form` and `base` are JSON (see `features/editor/draft.dart`).
@DataClassName('DraftRow')
class Drafts extends Table {
  TextColumn get localId => text()();
  TextColumn get ownerId => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get form => text()();
  TextColumn get base => text().nullable()();
  IntColumn get localRevision => integer().withDefault(const Constant(0))();
  IntColumn get syncedRevision => integer().withDefault(const Constant(0))();
  IntColumn get conflictVersion => integer().nullable()();
  TextColumn get syncError => text().nullable()();
  BoolColumn get publishRequested => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {localId};
}

enum SyncKind { save, publish, delete }

/// A change waiting to be sent, processed oldest first. A `save` op carries no payload: it
/// sends whatever the draft holds when it runs.
@DataClassName('SyncOpRow')
class SyncOps extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get draftId => text()();
  TextColumn get kind => textEnum<SyncKind>()();

  /// For `delete`: the recipe to delete (its draft row is already gone).
  TextColumn get serverId => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

/// A saved recipe kept for offline reading and cooking. `detail` is JSON
/// (`RecipeDetail.toJson`); its cover image is cached as a file by `ImageFiles`.
@DataClassName('OfflineRecipeRow')
class OfflineRecipes extends Table {
  TextColumn get ownerId => text()();
  TextColumn get recipeId => text()();
  TextColumn get detail => text()();
  DateTimeColumn get storedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {ownerId, recipeId};
}

/// Where the user is in cooking mode for a recipe (JSON, see `CookingProgress`). Resumes on
/// this device without a network; the server copy (`/v1/cooking-sessions`) resumes elsewhere.
@DataClassName('CookingProgressRow')
class CookingProgressEntries extends Table {
  TextColumn get ownerId => text()();
  TextColumn get recipeId => text()();
  TextColumn get progress => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {ownerId, recipeId};
}

@DriftDatabase(tables: [Drafts, SyncOps, OfflineRecipes, CookingProgressEntries])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(offlineRecipes);
      if (from < 3) await m.createTable(cookingProgressEntries);
    },
  );
}

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final db = LocalDatabase(driftDatabase(name: 'crispai'));
  ref.onDispose(db.close);
  return db;
});
