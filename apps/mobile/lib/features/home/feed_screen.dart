import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';

/// One feed in full, as a grid: where a home row's "all" link goes.
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key, required this.feed});

  final Feed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final repo = ref.watch(recipeRepositoryProvider);
    final (title, empty, body) = switch (feed) {
      Feed.trending => (t.homeTrending, t.emptyRecipes, null),
      Feed.newest => (t.homeNewest, t.emptyRecipes, null),
      Feed.following => (t.homeFollowing, t.emptyRecipes, t.homeFollowingEmpty),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PagedRecipeGrid(
        load: (cursor) => repo.feed(feed, cursor: cursor),
        empty: empty,
        emptyBody: body,
      ),
    );
  }
}
