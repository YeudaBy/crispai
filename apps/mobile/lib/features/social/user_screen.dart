import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/feedback.dart';
import '../../app/floating_bar.dart';
import '../../app/motion_widgets.dart';
import '../../app/steam_loader.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../collections/collections_repository.dart';
import 'profile_header.dart';
import 'profile_view.dart';
import 'report_sheet.dart';
import 'social_repository.dart';

/// A public profile, by handle.
final profileProvider = FutureProvider.autoDispose.family<Profile, String>(
  (ref, handle) => ref.watch(socialRepositoryProvider).profile(handle),
);

/// How the viewer and a user stand (following, followed by, blocked), by user id.
final _relationshipProvider = FutureProvider.autoDispose.family<Relationship, String>(
  (ref, userId) => ref.watch(socialRepositoryProvider).relationship(userId),
);

/// Someone's public collections, by user id. Empty when they have none, or on error, so the
/// profile simply shows no collections tab.
final publicCollectionsProvider = FutureProvider.autoDispose.family<List<CollectionInfo>, String>((
  ref,
  userId,
) async {
  try {
    return await ref.watch(collectionsRepositoryProvider).publicOf(userId);
  } catch (_) {
    return const [];
  }
});

/// Someone's public profile: who they are, a follow button, then their recipes, their public
/// collections when they have any, and their activity as far as they let the viewer see it.
class UserScreen extends ConsumerWidget {
  const UserScreen({super.key, required this.handle});
  final String handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(profileProvider(handle));
    final profile = async.value;
    if (profile == null) {
      return Scaffold(
        body: Stack(
          children: [
            Center(
              child: async.hasError
                  ? ShadButton.outline(
                      onPressed: () => ref.invalidate(profileProvider(handle)),
                      child: Text(t.retry),
                    )
                  : const SteamLoader(),
            ),
            const FloatingTopBar(),
          ],
        ),
      );
    }
    final viewer = ref.watch(sessionProvider).value;
    final theme = Theme.of(context);
    final author = profile.author;
    final me = viewer != null && viewer.id == author.id;
    final other = viewer != null && !me;
    final relationship = other ? ref.watch(_relationshipProvider(author.id)).value : null;
    final blocked = relationship?.blocked ?? false;
    void refresh() {
      ref.invalidate(_relationshipProvider(author.id));
      ref.invalidate(profileProvider(handle));
    }

    Widget follow() => viewer == null
        ? ShadButton(
            width: double.infinity,
            onPressed: () => context.push('/login'),
            child: Text(t.follow),
          )
        : FollowButton(
            // A new key once the relationship arrives, so the button starts from what the
            // server says.
            key: ValueKey(relationship?.following),
            userId: author.id,
            initial: relationship?.following,
            onChanged: refresh,
          );

    final Widget main;
    if (me) {
      main = ShadButton.outline(
        width: double.infinity,
        onPressed: () => context.push('/settings/profile'),
        leading: const AppIcon(TablerIcon.pencil, size: 16),
        child: Flexible(child: Text(t.editProfile, overflow: TextOverflow.ellipsis)),
      );
    } else if (blocked) {
      main = Text(t.blockedNotice, style: theme.textTheme.bodySmall);
    } else {
      main = follow();
    }
    final access = blocked
        ? ActivityAccess.hidden
        : activityAccess(
            me: me,
            visibility: profile.activityVisibility,
            following: relationship?.following ?? false,
          );
    return Scaffold(
      body: ProfileView(
        key: ValueKey(author.id),
        handle: handle,
        author: author,
        recipeCount: profile.recipeCount,
        bannerUrl: profile.bannerUrl,
        collections: ref.watch(publicCollectionsProvider(author.id)).value ?? const [],
        activity: access,
        me: me,
        lockedAction: follow(),
        emptyRecipesBody: me ? t.emptyRecipesOwnBody : null,
        header: ProfileHeader(
          author: author,
          recipeCount: profile.recipeCount,
          followerCount: profile.followerCount,
          followingCount: profile.followingCount,
          verified: profile.verifiedCreator,
          chef: profile.verifiedChef,
          followsYou: relationship?.followedBy ?? false,
          bio: profile.bio,
          links: profile.links,
          joined: profile.joined,
          actions: Row(children: [Expanded(child: main)]),
        ),
        topBar: FloatingTopBar(
          menu: _UserMenu(
            userId: author.id,
            other: other,
            blocked: blocked,
            onShare: () => shareProfile(context, ref, author),
            onBlockChanged: refresh,
          ),
        ),
      ),
    );
  }
}

/// The profile's ⋮ menu, floating at the top: share and, on someone else's profile, report and
/// block.
class _UserMenu extends ConsumerWidget {
  const _UserMenu({
    required this.userId,
    required this.other,
    required this.blocked,
    required this.onShare,
    required this.onBlockChanged,
  });
  final String userId;

  /// Whether a signed-in viewer is looking at someone else, who they can report or block.
  final bool other;
  final bool blocked;
  final VoidCallback onShare;
  final VoidCallback onBlockChanged;

  Future<void> _setBlocked(BuildContext context, WidgetRef ref, bool block) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    if (block) {
      final sure = await confirmAction(
        context,
        message: t.blockConfirm,
        confirm: t.block,
        destructive: true,
      );
      if (!sure) return;
    }
    try {
      await ref.read(socialRepositoryProvider).setBlocked(userId, block);
      onBlockChanged();
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    Widget item(TablerIcon icon, String label) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: AppIcon(icon, size: 20),
      title: Text(label),
    );
    final p = AppPalette.of(Theme.of(context).brightness);
    return PopupMenuButton<void>(
      tooltip: t.moreActions,
      style: floatingRoundStyle(context),
      icon: AppIcon(TablerIcon.more, size: 20, color: p.ink),
      itemBuilder: (_) => [
        PopupMenuItem(onTap: onShare, child: item(TablerIcon.share, t.shareProfile)),
        if (other) ...[
          PopupMenuItem(
            onTap: () => showReportSheet(context, ref, ReportTarget.user, userId),
            child: item(TablerIcon.flag, t.reportUser),
          ),
          PopupMenuItem(
            onTap: () => _setBlocked(context, ref, !blocked),
            child: item(TablerIcon.block, blocked ? t.unblock : t.block),
          ),
        ],
      ],
    );
  }
}

/// Follow, filled; once following, outlined with a check. Turning it on pops and taps the
/// phone like a like does.
class FollowButton extends ConsumerStatefulWidget {
  const FollowButton({super.key, required this.userId, this.initial, this.onChanged});
  final String userId;

  /// Whether the viewer already follows them; null while that's still loading.
  final bool? initial;
  final VoidCallback? onChanged;

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  late bool? _following = widget.initial;
  bool _busy = false;

  Future<void> _toggle() async {
    final want = !(_following ?? false);
    if (want) AppFeedback.confirm();
    setState(() {
      _busy = true;
      _following = want;
    });
    try {
      final now = await ref.read(socialRepositoryProvider).setFollowing(widget.userId, want);
      if (mounted) setState(() => _following = now);
      widget.onChanged?.call();
    } catch (_) {
      if (mounted) {
        setState(() => _following = !want);
        AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final following = _following;
    final Widget button = following == true
        ? ShadButton.outline(
            width: double.infinity,
            enabled: !_busy,
            onPressed: _busy ? null : _toggle,
            leading: const AppIcon(TablerIcon.tick, size: 16),
            child: Flexible(child: Text(t.followingState, overflow: TextOverflow.ellipsis)),
          )
        : ShadButton(
            width: double.infinity,
            enabled: !(following == null || _busy),
            onPressed: following == null || _busy ? null : _toggle,
            child: Flexible(child: Text(t.follow, overflow: TextOverflow.ellipsis)),
          );
    return PopOnToggle(on: following == true, child: button);
  }
}
