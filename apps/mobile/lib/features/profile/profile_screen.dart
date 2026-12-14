import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/drafts_screen.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import '../saved/saved_screen.dart';
import '../recipes/domain.dart';
import '../social/profile_header.dart';
import '../social/user_screen.dart' show profileProvider;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(t.tabProfile),
          actions: const [_CookingChatButton(), _SettingsButton()],
        ),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    final repo = ref.watch(recipeRepositoryProvider);
    // Links, the join date and the following count come from the public profile; the rest
    // from the session, so an edit shows at once. Refetched whenever the session changes.
    ref.listen(sessionProvider, (_, _) => ref.invalidate(profileProvider(viewer.handle)));
    final public = ref.watch(profileProvider(viewer.handle)).value;
    final mine = public != null && public.author.id == viewer.id ? public : null;
    final author = Author(
      id: viewer.id,
      handle: viewer.handle,
      displayName: viewer.displayName,
      avatarUrl: viewer.avatarUrl,
      defaultAvatar: viewer.defaultAvatar,
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          const _CookingChatButton(),
          IconButton(
            tooltip: t.myRecipes,
            onPressed: () => context.push('/drafts'),
            icon: AppIcon(TablerIcon.notes, semanticLabel: t.myRecipes),
          ),
          const _SettingsButton(),
        ],
      ),
      floatingActionButton: NewRecipeButton(ownerId: viewer.id),
      body: PagedRecipeGrid(
        key: ValueKey(viewer.id),
        header: ProfileHeader(
          author: author,
          recipeCount: viewer.recipeCount,
          followerCount: viewer.followerCount,
          followingCount: mine?.followingCount,
          verified: mine?.verifiedCreator ?? false,
          bio: viewer.bio,
          links: mine?.links ?? const [],
          joined: mine?.joined,
          bannerUrl: viewer.bannerUrl,
          actions: Row(
            children: [
              Expanded(
                child: ShadButton.outline(
                  width: double.infinity,
                  onPressed: () => context.push('/settings/profile'),
                  leading: const AppIcon(TablerIcon.pencil, size: 16),
                  child: Flexible(child: Text(t.editProfile, overflow: TextOverflow.ellipsis)),
                ),
              ),
              const SizedBox(width: 8),
              ProfileRoundButton(
                icon: TablerIcon.share,
                label: t.shareProfile,
                onPressed: () => shareProfile(context, ref, author),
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

/// "What's cooking", the chat of what people cook now. It sat in home's top row until that row
/// went; home also shows a preview of it.
class _CookingChatButton extends StatelessWidget {
  const _CookingChatButton();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return IconButton(
      tooltip: t.activityTitle,
      onPressed: () => context.push('/activity'),
      icon: AppIcon(TablerIcon.flame, semanticLabel: t.activityTitle),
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
