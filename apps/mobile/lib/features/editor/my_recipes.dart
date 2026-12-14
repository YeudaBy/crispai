import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../recipes/domain.dart';

/// The signed-in person's own recipes on the server, by status: the website's "My recipes"
/// (/kitchen). It includes drafts started on the website, which the drafts on this phone do not.

enum MyRecipeStatus { draft, published, archived }

class MyRecipe {
  const MyRecipe({
    required this.id,
    required this.title,
    required this.status,
    required this.updatedAt,
    this.visibility = 'public',
  });

  final String id;
  final String title;
  final MyRecipeStatus status;
  final DateTime updatedAt;

  /// public, unlisted or private.
  final String visibility;
}

final myRecipesRepositoryProvider = Provider<MyRecipesRepository>(
  (ref) => ApiMyRecipesRepository(ref.watch(apiProvider)),
);

abstract class MyRecipesRepository {
  /// Newest first. [status] null means all of them.
  Future<Paged<MyRecipe>> list({MyRecipeStatus? status, String? cursor});
}

class ApiMyRecipesRepository implements MyRecipesRepository {
  ApiMyRecipesRepository(this._api);
  final api.CrispaiApi _api;

  @override
  Future<Paged<MyRecipe>> list({MyRecipeStatus? status, String? cursor}) async {
    final page = (await _api.getRecipesApi().meListRecipes(
      status: switch (status) {
        null => null,
        MyRecipeStatus.draft => api.RecipeStatus.draft,
        MyRecipeStatus.published => api.RecipeStatus.published,
        MyRecipeStatus.archived => api.RecipeStatus.archived,
      },
      cursor: cursor,
      limit: 24,
    )).data!;
    return Paged(page.items.map(myRecipeFrom).toList(), page.nextCursor);
  }
}

MyRecipe myRecipeFrom(api.RecipeSummary r) => MyRecipe(
  id: r.id,
  title: r.title,
  status: switch (r.status) {
    api.RecipeStatus.published => MyRecipeStatus.published,
    api.RecipeStatus.archived => MyRecipeStatus.archived,
    _ => MyRecipeStatus.draft,
  },
  updatedAt: r.updatedAt,
  visibility: r.visibility.name,
);
