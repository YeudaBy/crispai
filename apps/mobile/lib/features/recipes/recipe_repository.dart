import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import 'domain.dart';

enum Feed { trending, newest, following }

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => ApiRecipeRepository(ref.watch(apiProvider)),
);

abstract class RecipeRepository {
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor});
  Future<Paged<RecipeCardData>> search(String query, {String? cursor});
  Future<Paged<RecipeCardData>> saved({String? cursor});
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor});
  Future<RecipeDetail> recipe(String id, {double? servings});
  Future<({bool liked, int likes})> setLiked(String id, bool liked);
  Future<({bool saved, int saves})> setSaved(String id, bool saved);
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
  Future<Paged<RecipeCardData>> search(String query, {String? cursor}) async {
    // The generated `recipesSearch` throws when the optional `diet` list is null, so build
    // the query here and let the generated serializers read the response.
    final response = await _api.dio.get<Object>(
      '/v1/recipes',
      queryParameters: {if (query.trim().isNotEmpty) 'q': query.trim(), 'cursor': ?cursor},
    );
    return _page(_api.serializers.deserializeWith(api.PageRecipeSummary.serializer, response.data));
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
  Future<({bool saved, int saves})> setSaved(String id, bool saved) async {
    final s = _api.getSocialApi();
    final state = saved
        ? (await s.recipesSave(recipeId: id)).data!
        : (await s.recipesUnsave(recipeId: id)).data!;
    return (saved: state.saved, saves: state.saveCount);
  }
}
