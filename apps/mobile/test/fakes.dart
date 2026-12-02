import 'package:crispai/core/api.dart';

import 'dart:io';

import 'package:crispai/core/clock_timers.dart';
import 'package:crispai/core/image_files.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/core/token_store.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/editor/recipe_remote.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/recipes/recipe_repository.dart';
import 'package:crispai/features/search/search_filters.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

const _author = Author(id: 'u1', handle: 'noa_cooks', displayName: 'נועה כהן');

final sampleRecipe = RecipeDetail(
  id: 'r1',
  title: 'שקשוקה',
  language: 'he',
  author: _author,
  servings: 4,
  servingsUnit: 'servings',
  totalMinutes: 35,
  ingredients: const [
    IngredientGroup(
      items: [
        Ingredient(id: 'i1', display: '2 כפות שמן זית'),
        Ingredient(id: 'i2', display: '6 ביצים'),
      ],
    ),
  ],
  steps: const [
    RecipeStep(
      id: 's1',
      number: 1,
      text: 'מחממים שמן ומבשלים 10 דקות.',
      timers: [TimerSpec(id: 't1', seconds: 600)],
      ingredientIds: ['i1'],
    ),
    RecipeStep(id: 's2', number: 2, text: 'שוברים פנימה את הביצים.', ingredientIds: ['i2']),
  ],
);

class FakeRecipeRepository implements RecipeRepository {
  int likeCalls = 0;

  Paged<RecipeCardData> get _page => Paged([
    for (var i = 0; i < 3; i++)
      RecipeCardData(id: 'r$i', title: 'מתכון $i', author: _author, totalMinutes: 20 + i),
  ], null);

  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) async => _page;
  @override
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  }) async {
    lastFilters = filters;
    return _page;
  }

  SearchFilters? lastFilters;

  @override
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor}) async => Paged([
    PantryMatch(recipe: _page.items.first, matched: have.take(1).toList(), missing: 2, total: 4),
  ], null);

  @override
  Future<({List<TaxonomyOption> categories, List<TaxonomyOption> diets})> taxonomy() async => (
    categories: const [TaxonomyOption('soups', 'מרקים'), TaxonomyOption('breakfast', 'ארוחת בוקר')],
    diets: const [TaxonomyOption('vegan', 'טבעוני')],
  );
  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) async => _page;
  @override
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor}) async => _page;
  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async => sampleRecipe;
  @override
  Future<({bool liked, int likes})> setLiked(String id, bool liked) async {
    likeCalls++;
    return (liked: liked, likes: liked ? 1 : 0);
  }

  @override
  Future<({bool saved, int saves})> setSaved(String id, bool saved) async =>
      (saved: saved, saves: saved ? 1 : 0);
}

class FakeClockTimers implements ClockTimers {
  final started = <(Duration, String)>[];
  bool accept = true;

  @override
  Future<bool> start(Duration duration, String label) async {
    started.add((duration, label));
    return accept;
  }
}

const sampleViewer = Viewer(
  id: 'u1',
  handle: 'noa_cooks',
  displayName: 'נועה כהן',
  emailVerified: true,
);

/// A session that is already signed in as [viewer].
class FakeSession extends SessionController {
  FakeSession(this.viewer);
  final Viewer? viewer;

  @override
  Future<Viewer?> build() async => viewer;
}

List<Override> fakeOverrides(
  FakeRecipeRepository repo, {
  ClockTimers? clock,
  Viewer? viewer,
  LocalDatabase? db,
  RecipeRemote? remote,
}) => [
  clockTimersProvider.overrideWithValue(clock ?? FakeClockTimers()),
  recipeRepositoryProvider.overrideWithValue(repo),
  apiRecipeRepositoryProvider.overrideWithValue(repo),
  imageFilesProvider.overrideWithValue(FakeImageFiles()),
  tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
  if (viewer != null) sessionProvider.overrideWith(() => FakeSession(viewer)),
  if (db != null) localDatabaseProvider.overrideWithValue(db),
  if (remote != null) recipeRemoteProvider.overrideWithValue(remote),
];

/// Records image downloads without touching the network or the disk.
class FakeImageFiles implements ImageFiles {
  final stored = <String>{};
  @override
  Future<void> init() async {}
  @override
  File? localFile(String url) => stored.contains(url) ? File('/tmp/$url') : null;
  @override
  Future<void> download(String url) async => stored.add(url);
  @override
  Future<void> remove(String url) async => stored.remove(url);
}
