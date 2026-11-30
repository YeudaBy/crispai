import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final repo = ref.watch(recipeRepositoryProvider);
    final signedIn = ref.watch(sessionProvider).value != null;
    final feeds = [
      (Feed.trending, t.homeTrending, t.emptyRecipes),
      (Feed.newest, t.homeNewest, t.emptyRecipes),
      if (signedIn) (Feed.following, t.homeFollowing, t.homeFollowingEmpty),
    ];
    return DefaultTabController(
      key: ValueKey(feeds.length),
      length: feeds.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.appName),
          bottom: TabBar(tabs: [for (final (_, label, _) in feeds) Tab(text: label)]),
        ),
        body: TabBarView(
          children: [
            for (final (feed, _, empty) in feeds)
              PagedRecipeGrid(
                key: PageStorageKey(feed),
                load: (cursor) => repo.feed(feed, cursor: cursor),
                empty: empty,
              ),
          ],
        ),
      ),
    );
  }
}
