import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/user_avatar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/drafts_screen.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import '../saved/saved_screen.dart';
import '../social/comments_screen.dart' show textDirectionOf;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.tabProfile), actions: const [_SettingsButton()]),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    final repo = ref.watch(recipeRepositoryProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(viewer.displayName),
        actions: [
          IconButton(
            tooltip: t.drafts,
            onPressed: () => context.push('/drafts'),
            icon: AppIcon(TablerIcon.notes, semanticLabel: t.drafts),
          ),
          const _SettingsButton(),
        ],
      ),
      floatingActionButton: NewRecipeButton(ownerId: viewer.id),
      body: PagedRecipeGrid(
        key: ValueKey(viewer.id),
        header: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(
                    name: viewer.displayName,
                    url: viewer.avatarUrl,
                    defaultAvatar: viewer.defaultAvatar,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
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
                ],
              ),
              if (viewer.bio != null && viewer.bio!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(viewer.bio!, textDirection: textDirectionOf(viewer.bio!)),
              ],
              const SizedBox(height: 12),
              ShadButton.outline(
                onPressed: () => context.push('/settings/profile'),
                leading: const AppIcon(TablerIcon.pencil, size: 16),
                child: Flexible(child: Text(t.editProfile)),
              ),
            ],
          ),
        ),
        load: (cursor) => repo.byAuthor(viewer.handle, cursor: cursor),
        empty: t.emptyRecipes,
        emptyBody: t.emptyRecipesOwnBody,
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return IconButton(
      tooltip: t.settings,
      onPressed: () => context.push('/settings'),
      icon: AppIcon(TablerIcon.settings, semanticLabel: t.settings),
    );
  }
}
