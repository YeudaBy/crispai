import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/image_files.dart';
import '../../core/local_db.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import '../search/search_filters.dart';

final offlineLibraryProvider = Provider<OfflineLibrary>(
  (ref) => OfflineLibrary(ref.watch(localDatabaseProvider), ref.watch(imageFilesProvider)),
);

/// Saved recipes kept on the device, with their cover images, for reading and cooking offline.
/// Every recipe in the user's "Saved" collection is kept; [refresh] brings the device in line.
class OfflineLibrary {
  OfflineLibrary(this._db, this._images, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final LocalDatabase _db;
  final ImageFiles _images;
  final DateTime Function() _now;

  Future<void> keep(String ownerId, RecipeDetail recipe) async {
    await _db
        .into(_db.offlineRecipes)
        .insertOnConflictUpdate(
          OfflineRecipesCompanion.insert(
            ownerId: ownerId,
            recipeId: recipe.id,
            detail: jsonEncode(recipe.copyWith(fromDevice: false).toJson()),
            storedAt: _now(),
          ),
        );
    final cover = recipe.coverUrl;
    if (cover != null) {
      try {
        await _images.download(cover);
      } catch (_) {
        // The text is what matters offline; the image is retried on the next refresh.
      }
    }
  }

  Future<void> remove(String ownerId, String recipeId) async {
    final existing = await get(ownerId, recipeId);
    await (_db.delete(
      _db.offlineRecipes,
    )..where((r) => r.ownerId.equals(ownerId) & r.recipeId.equals(recipeId))).go();
    final cover = existing?.coverUrl;
    if (cover != null) await _images.remove(cover);
  }

  Future<bool> has(String ownerId, String recipeId) async =>
      await (_db.selectOnly(_db.offlineRecipes)
            ..addColumns([_db.offlineRecipes.recipeId])
            ..where(
              _db.offlineRecipes.ownerId.equals(ownerId) &
                  _db.offlineRecipes.recipeId.equals(recipeId),
            ))
          .getSingleOrNull() !=
      null;

  Future<RecipeDetail?> get(String ownerId, String recipeId) async {
    final row = await (_db.select(
      _db.offlineRecipes,
    )..where((r) => r.ownerId.equals(ownerId) & r.recipeId.equals(recipeId))).getSingleOrNull();
    return row == null ? null : _decode(row).copyWith(fromDevice: true);
  }

  /// Kept recipes, most recently stored first.
  Future<List<RecipeDetail>> all(String ownerId) async {
    final rows =
        await (_db.select(_db.offlineRecipes)
              ..where((r) => r.ownerId.equals(ownerId))
              ..orderBy([(r) => OrderingTerm.desc(r.storedAt)]))
            .get();
    return rows.map(_decode).toList();
  }

  /// Stores every saved recipe and drops the ones no longer saved. Reads the whole saved list
  /// first, so a network failure part way leaves the device copy as it was.
  Future<void> refresh(String ownerId, RecipeRepository remote) async {
    final saved = <String>[];
    String? cursor;
    do {
      final page = await remote.saved(cursor: cursor);
      saved.addAll(page.items.map((r) => r.id));
      cursor = page.nextCursor;
    } while (cursor != null && saved.length < 1000);

    final kept = {for (final r in await all(ownerId)) r.id};
    for (final id in kept.difference(saved.toSet())) {
      await remove(ownerId, id);
    }
    for (final id in saved) {
      await keep(ownerId, await remote.recipe(id));
    }
  }

  RecipeDetail _decode(OfflineRecipeRow row) =>
      RecipeDetail.fromJson((jsonDecode(row.detail) as Map).cast<String, Object?>());
}

/// True for failures where showing the device copy makes sense: no connection or a timeout.
bool isOffline(Object error) =>
    error is DioException &&
    (error.response == null ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout);

/// The recipe repository the app uses: the API, with the offline library as a fallback for
/// saved recipes, so the recipe page, cooking mode and the Saved tab work without a network.
class OfflineFirstRecipeRepository implements RecipeRepository {
  OfflineFirstRecipeRepository(this._remote, this._library, this._ownerId);

  final RecipeRepository _remote;
  final OfflineLibrary _library;
  final String? Function() _ownerId;

  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async {
    final owner = _ownerId();
    try {
      final recipe = await _remote.recipe(id, servings: servings);
      // Keep the device copy current (unscaled, so it matches the original recipe).
      if (owner != null && servings == null && await _library.has(owner, id)) {
        await _library.keep(owner, recipe);
      }
      return recipe;
    } catch (error) {
      if (owner == null || !isOffline(error)) rethrow;
      // Offline: the original quantities (scaling runs on the server).
      return await _library.get(owner, id) ?? (throw error);
    }
  }

  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) async {
    final owner = _ownerId();
    try {
      return await _remote.saved(cursor: cursor);
    } catch (error) {
      if (owner == null || cursor != null || !isOffline(error)) rethrow;
      return Paged([for (final r in await _library.all(owner)) r.toCard()], null);
    }
  }

  @override
  Future<String> fork(String id) => _remote.fork(id);

  @override
  Future<({bool saved, int saves})> setSaved(String id, bool saved) async {
    final result = await _remote.setSaved(id, saved);
    final owner = _ownerId();
    if (owner != null) {
      try {
        if (result.saved) {
          await _library.keep(owner, await _remote.recipe(id));
        } else {
          await _library.remove(owner, id);
        }
      } catch (_) {
        // The next refresh catches up.
      }
    }
    return result;
  }

  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) =>
      _remote.feed(feed, cursor: cursor);

  @override
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  }) => _remote.search(query, filters: filters, cursor: cursor);

  @override
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor}) =>
      _remote.byIngredients(have, cursor: cursor);

  @override
  Future<({List<TaxonomyOption> categories, List<TaxonomyOption> diets})> taxonomy() =>
      _remote.taxonomy();

  @override
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor}) =>
      _remote.byAuthor(handle, cursor: cursor);

  @override
  Future<({bool liked, int likes})> setLiked(String id, bool liked) => _remote.setLiked(id, liked);
}

/// Brings the offline library in line with the Saved collection, in the background. Failures
/// (usually no network) leave the device copy as it was.
Future<void> refreshOfflineLibrary(WidgetRef ref, String ownerId) async {
  final library = ref.read(offlineLibraryProvider);
  final remote = ref.read(apiRecipeRepositoryProvider);
  try {
    await ref.read(imageFilesProvider).init();
    await library.refresh(ownerId, remote);
  } catch (_) {
    // Retried on the next sign-in or visit to the Saved tab.
  }
}
