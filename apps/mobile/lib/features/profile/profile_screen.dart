import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import '../saved/saved_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.tabProfile)),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    final repo = ref.watch(recipeRepositoryProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(viewer.displayName),
        actions: [
          TextButton(
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
            child: Text(t.signOut),
          ),
        ],
      ),
      body: PagedRecipeGrid(
        key: ValueKey(viewer.id),
        header: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '@${viewer.handle}',
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${t.recipesCount(viewer.recipeCount)} · ${t.followersCount(viewer.followerCount)}',
              ),
            ],
          ),
        ),
        load: (cursor) => repo.byAuthor(viewer.handle, cursor: cursor),
        empty: t.emptyRecipes,
      ),
    );
  }
}
