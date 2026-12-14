import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import '../search/search_filters.dart';
import 'book_recipe.dart';
import 'book_store.dart';

/// Thrown for a book recipe that is no longer on the device.
class BookRecipeMissing implements Exception {
  const BookRecipeMissing(this.id);
  final String id;
}

/// The app's recipe repository with the user's own book in front: a book id (`b_…`) is read
/// from the device and scaled there, so the recipe page and chef mode work with no network.
/// Every other call goes to [_inner].
class BookFirstRecipeRepository implements RecipeRepository {
  BookFirstRecipeRepository(this._inner, this._book);

  final RecipeRepository _inner;
  final BookStore _book;

  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async {
    if (!isBookRecipeId(id)) return _inner.recipe(id, servings: servings);
    final entry = await _book.get(id);
    if (entry == null) throw BookRecipeMissing(id);
    return servings == null ? entry.recipe : scaleBookRecipe(entry.recipe, servings);
  }

  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) =>
      _inner.feed(feed, cursor: cursor);

  @override
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  }) => _inner.search(query, filters: filters, cursor: cursor);

  @override
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor}) =>
      _inner.byIngredients(have, cursor: cursor);

  @override
  Future<({List<TaxonomyOption> categories, List<TaxonomyOption> diets})> taxonomy() =>
      _inner.taxonomy();

  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) => _inner.saved(cursor: cursor);

  @override
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor}) =>
      _inner.byAuthor(handle, cursor: cursor);

  @override
  Future<({bool liked, int likes})> setLiked(String id, bool liked) => _inner.setLiked(id, liked);

  @override
  Future<({bool saved, int saves})> setSaved(String id, bool saved) => _inner.setSaved(id, saved);

  @override
  Future<String> fork(String id) => _inner.fork(id);
}
