import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/drafts_screen.dart';
import '../../app/floating_bar.dart';
import '../saved/saved_screen.dart';
import '../recipes/domain.dart';
import '../social/profile_header.dart';
import '../social/profile_view.dart';
import '../social/user_screen.dart' show profileProvider, publicCollectionsProvider;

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
      floatingActionButton: NewRecipeButton(ownerId: viewer.id),
      body: ProfileView(
        key: ValueKey(viewer.id),
        handle: viewer.handle,
        author: author,
        recipeCount: viewer.recipeCount,
        bannerUrl: viewer.bannerUrl,
        collections: ref.watch(publicCollectionsProvider(viewer.id)).value ?? const [],
        activity: ActivityAccess.open,
        me: true,
        emptyRecipesBody: t.emptyRecipesOwnBody,
        header: ProfileHeader(
          author: author,
          recipeCount: viewer.recipeCount,
          followerCount: viewer.followerCount,
          followingCount: mine?.followingCount,
          verified: mine?.verifiedCreator ?? false,
          chef: mine?.verifiedChef ?? false,
          bio: viewer.bio,
          links: mine?.links ?? const [],
          joined: mine?.joined,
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
        // The tab's own buttons float over the photo, where the app bar used to be.
        topBar: FloatingTopBar(
          menu: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _CookingChatButton(floating: true),
              const SizedBox(width: 8),
              IconButton(
                tooltip: t.myRecipes,
                style: floatingRoundStyle(context),
                onPressed: () => context.push('/drafts'),
                icon: AppIcon(TablerIcon.notes, size: 20, semanticLabel: t.myRecipes),
              ),
              const SizedBox(width: 8),
              const _SettingsButton(floating: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// "What's cooking", the chat of what people cook now. It sat in home's top row until that row
/// went; home also shows a preview of it.
class _CookingChatButton extends StatelessWidget {
  const _CookingChatButton({this.floating = false});

  /// Round, over a photo, rather than in an app bar.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return IconButton(
      tooltip: t.activityTitle,
      style: floating ? floatingRoundStyle(context) : null,
      onPressed: () => context.push('/activity'),
      icon: AppIcon(TablerIcon.flame, size: floating ? 20 : null, semanticLabel: t.activityTitle),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({this.floating = false});
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return IconButton(
      tooltip: t.settings,
      style: floating ? floatingRoundStyle(context) : null,
      onPressed: () => context.push('/settings'),
      icon: AppIcon(TablerIcon.settings, size: floating ? 20 : null, semanticLabel: t.settings),
    );
  }
}
