import 'package:crispai_api/crispai_api.dart' as api;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../auth/session.dart';
import '../book/book_repository.dart';
import '../book/book_store.dart';
import '../library/offline_library.dart';
import '../search/search_filters.dart';
import 'domain.dart';

enum Feed { trending, newest, following }

/// The API alone. Most code wants [recipeRepositoryProvider].
final apiRecipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => ApiRecipeRepository(ref.watch(apiProvider)),
);

/// The user's book on the device for book recipes; otherwise the API, with the offline library
/// as a fallback for saved recipes.
final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => BookFirstRecipeRepository(
    OfflineFirstRecipeRepository(
      ref.watch(apiRecipeRepositoryProvider),
      ref.watch(offlineLibraryProvider),
      () => ref.read(sessionProvider).value?.id,
    ),
    ref.watch(bookStoreProvider),
  ),
);

abstract class RecipeRepository {
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor});
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  });
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor});
  Future<Taxonomy> taxonomy();
  Future<Paged<RecipeCardData>> saved({String? cursor});
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor});
  Future<RecipeDetail> recipe(String id, {double? servings});
  Future<({bool liked, int likes})> setLiked(String id, bool liked);
  Future<({bool saved, int saves})> setSaved(String id, bool saved);

  /// Makes a private draft copy of a published recipe for the viewer; returns the copy's id.
  Future<String> fork(String id);
}

class ApiRecipeRepository implements RecipeRepository {
  ApiRecipeRepository(this._api);
  final api.CrispaiApi _api;

  Paged<RecipeCardData> _page(api.PageRecipeSummary? page) =>
      Paged(page?.items.map(cardFrom).toList() ?? const [], page?.nextCursor);

  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) async {
    final f = _api.getFeedApi();
    final response = switch (feed) {
      Feed.trending => await f.feedTrending(cursor: cursor),
      Feed.newest => await f.feedDiscover(cursor: cursor),
      Feed.following => await f.feedFollowing(cursor: cursor),
    };
    return _page(response.data);
  }

  @override
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  }) async {
    // The generated `recipesSearch` throws when the optional `diet` list is null, so build
    // the query here and let the generated serializers read the response.
    final response = await _api.dio.get<Object>(
      '/v1/recipes',
      queryParameters: {...filters.toQuery(query), 'cursor': ?cursor},
      options: Options(listFormat: ListFormat.multi),
    );
    return _page(_api.serializers.deserializeWith(api.PageRecipeSummary.serializer, response.data));
  }

  @override
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor}) async {
    final response = await _api.dio.get<Object>(
      '/v1/recipes/by-ingredients',
      queryParameters: {'have': have, 'cursor': ?cursor},
      options: Options(listFormat: ListFormat.multi),
    );
    final page = _api.serializers.deserializeWith(
      api.PageIngredientMatch.serializer,
      response.data,
    )!;
    return Paged([
      for (final m in page.items)
        PantryMatch(
          recipe: cardFrom(m.recipe),
          matched: m.matched.toList(),
          missing: m.missingCount,
          total: m.totalCount,
        ),
    ], page.nextCursor);
  }

  @override
  Future<Taxonomy> taxonomy() async {
    final t = _api.getTaxonomyApi();
    final categories = (await t.taxonomyCategories()).data;
    final diets = (await t.taxonomyDietaryFlags()).data;
    // Cuisines only name a cuisine filter that came from a link; without them the chip shows
    // the slug, so a failure here shouldn't take the other filters down.
    final cuisines = await t.taxonomyCuisines().then((r) => r.data).catchError((_) => null);
    return (
      cuisines: [for (final c in cuisines ?? <api.CuisineOut>[]) TaxonomyOption(c.slug, c.name)],
      categories: [
        for (final c in categories ?? <api.CategoryOut>[]) TaxonomyOption(c.slug, c.name),
      ],
      diets: [for (final d in diets ?? <api.DietaryFlagOut>[]) TaxonomyOption(d.code, d.name)],
    );
  }

  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) async {
    final collections = (await _api.getCollectionsApi().collectionsListMine()).data;
    final saved = collections?.where((c) => c.isDefault).firstOrNull;
    if (saved == null) return const Paged([], null);
    final response = await _api.getCollectionsApi().collectionsRecipes(
      collectionId: saved.id,
      cursor: cursor,
    );
    return _page(response.data);
  }

  @override
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor}) async {
    final response = await _api.getRecipesApi().usersListRecipes(handle: handle, cursor: cursor);
    return _page(response.data);
  }

  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async {
    // `servings` is an anyOf(number, string) in the schema; send it as a plain query value.
    final response = await _api.dio.get<Object>(
      '/v1/recipes/$id',
      queryParameters: {if (servings != null) 'servings': formatServings(servings)},
    );
    final document = _api.serializers.deserializeWith(
      api.RecipeDocument.serializer,
      response.data,
    )!;
    return detailFrom(document);
  }

  @override
  Future<({bool liked, int likes})> setLiked(String id, bool liked) async {
    final s = _api.getSocialApi();
    final state = liked
        ? (await s.recipesLike(recipeId: id)).data!
        : (await s.recipesUnlike(recipeId: id)).data!;
    return (liked: state.liked, likes: state.likeCount);
  }

  @override
  Future<String> fork(String id) async =>
      (await _api.getRecipesApi().recipesFork(recipeId: id)).data!.id;

  @override
  Future<({bool saved, int saves})> setSaved(String id, bool saved) async {
    final s = _api.getSocialApi();
    final state = saved
        ? (await s.recipesSave(recipeId: id)).data!
        : (await s.recipesUnsave(recipeId: id)).data!;
    return (saved: state.saved, saves: state.saveCount);
  }
}
