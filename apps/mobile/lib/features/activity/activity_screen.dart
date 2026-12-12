import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/motion_widgets.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/user_avatar.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/domain.dart' show Author;
import '../social/comments_screen.dart' show textDirectionOf;
import 'activity_repository.dart';

/// "What's cooking": what people made, published and commented on lately, newest first. Signed
/// in, it opens on the people you follow and has a second tab for everyone; signed out, it
/// shows everyone. The same feed as the website's /feed.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  ActivityScope? _picked;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    final scope = signedIn ? (_picked ?? ActivityScope.following) : ActivityScope.everyone;
    return Scaffold(
      appBar: AppBar(title: Text(t.activityTitle)),
      body: _ActivityList(
        key: ValueKey(scope),
        scope: scope,
        header: _Header(
          signedIn: signedIn,
          scope: scope,
          onScope: (value) => setState(() => _picked = value),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.signedIn, required this.scope, required this.onScope});
  final bool signedIn;
  final ActivityScope scope;
  final ValueChanged<ActivityScope> onScope;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(color: p.inkMuted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.activityIntro, style: muted),
          const SizedBox(height: 12),
          if (signedIn) ...[
            AppSegmented<ActivityScope>(
              value: scope,
              onChanged: onScope,
              options: [
                (ActivityScope.following, t.activityFollowing, null),
                (ActivityScope.everyone, t.activityEveryone, null),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t.activityPrivacy, style: muted),
                AppLink(label: t.activityPrivacyAction, onTap: () => context.push('/settings')),
              ],
            ),
          ] else
            Row(
              children: [
                Expanded(child: Text(t.activitySignInForFollowing, style: muted)),
                ShadButton.ghost(onPressed: () => context.push('/login'), child: Text(t.signIn)),
              ],
            ),
        ],
      ),
    );
  }
}

/// One tab: loads a page at a time as the list nears its end, and pulls to refresh.
class _ActivityList extends ConsumerStatefulWidget {
  const _ActivityList({super.key, required this.scope, required this.header});
  final ActivityScope scope;
  final Widget header;

  @override
  ConsumerState<_ActivityList> createState() => _ActivityListState();
}

class _ActivityListState extends ConsumerState<_ActivityList> {
  final _items = <ActivityItem>[];
  final _shown = <String>{};
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _more();
  }

  Future<void> _more() async {
    if (_loading || _done) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref.read(activityRepositoryProvider).feed(widget.scope, cursor: _cursor);
      if (!mounted) return;
      setState(() {
        final seen = _items.map((i) => i.id).toSet();
        _items.addAll(page.items.where((i) => !seen.contains(i.id)));
        _cursor = page.nextCursor;
        _done = page.nextCursor == null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _shown.clear();
      _cursor = null;
      _done = false;
    });
    await _more();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final following = widget.scope == ActivityScope.following;
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: widget.header),
          if (_items.isEmpty && !_loading && _error == null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  art: EmptyArt.recipes,
                  title: following ? t.activityEmptyFollowing : t.activityEmptyEveryone,
                  body: following ? t.activityEmptyFollowingBody : t.activityEmptyEveryoneBody,
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList.separated(
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index >= _items.length - 3) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _more());
                }
                final item = _items[index];
                return FadeInOnce(
                  key: ValueKey(item.id),
                  animate: _shown.add(item.id),
                  child: ActivityCard(item: item, now: now),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, 16, 0, 24 + MediaQuery.paddingOf(context).bottom),
              child: Center(
                child: _loading
                    ? const SteamLoader()
                    : _error != null
                    ? Column(
                        children: [
                          Text(t.errorGeneric),
                          ShadButton.ghost(onPressed: _more, child: Text(t.retry)),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How long ago, the way people say it ("לפני שעתיים"); a date after a week.
String activityWhen(AppLocalizations t, DateTime now, DateTime at) {
  final ago = now.difference(at.toLocal());
  if (ago.inMinutes < 1) return t.activityJustNow;
  if (ago.inHours < 1) return t.activityMinutesAgo(ago.inMinutes);
  if (ago.inDays < 1) return t.activityHoursAgo(ago.inHours);
  if (ago.inDays < 7) return t.activityDaysAgo(ago.inDays);
  return DateFormat.yMMMd('he').format(at.toLocal());
}

/// One post in the feed: who (or "someone"), what they did and when, the recipe's title as a
/// link, their note or comment, and the photo when there is one.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.item, required this.now});
  final ActivityItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final actor = item.actor;
    final recipe = item.recipe;
    // A published recipe shows its cover; a cooked post only its own photo.
    final photo = item.photoUrl ?? (item.kind == ActivityKind.published ? recipe.coverUrl : null);
    final verb = switch (item.kind) {
      ActivityKind.cooked => t.activityCooked,
      ActivityKind.published => t.activityPublished,
      ActivityKind.commented => t.activityCommented,
    };
    final showFrom =
        item.kind != ActivityKind.published && (actor == null || actor.id != recipe.author.id);
    void openRecipe() => context.push('/r/${recipe.id}');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: _Who(actor: actor)),
                Text(
                  activityWhen(t, now, item.createdAt),
                  style: text.bodySmall?.copyWith(color: p.inkMuted),
                ),
              ],
            ),
            Semantics(
              link: true,
              child: InkWell(
                onTap: openRecipe,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$verb '),
                          // Isolated, so an English title keeps its own order inside the
                          // Hebrew sentence.
                          TextSpan(
                            text: '\u2068${recipe.title}\u2069',
                            style: TextStyle(color: p.ink, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      style: text.bodyLarge?.copyWith(color: p.inkSoft),
                    ),
                  ),
                ),
              ),
            ),
            if (item.text != null) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsetsDirectional.only(start: 12),
                decoration: BoxDecoration(
                  border: BorderDirectional(start: BorderSide(color: p.accent, width: 2)),
                ),
                child: Text(
                  item.text!,
                  textDirection: textDirectionOf(item.text!),
                  style: text.bodyMedium?.copyWith(color: p.ink),
                ),
              ),
            ],
            if (photo != null) ...[
              const SizedBox(height: 12),
              PressScale(
                borderRadius: BorderRadius.circular(12),
                onTap: openRecipe,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: ColoredBox(
                      color: p.surface2,
                      child: RecipeImage(
                        photo,
                        semanticLabel: actor == null
                            ? t.activityPhotoAltSomeone(recipe.title)
                            : t.activityPhotoAlt(recipe.title, actor.displayName),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (showFrom) ...[
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TapTarget(
                  onTap: () => context.push('/u/${recipe.author.handle}'),
                  child: Text(
                    t.activityFrom(recipe.author.displayName),
                    style: text.bodySmall?.copyWith(color: p.inkMuted),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The avatar and name, a link to their profile; or a chef's hat and "someone".
class _Who extends StatelessWidget {
  const _Who({required this.actor});
  final Author? actor;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final style = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500);
    final who = actor;
    if (who == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: p.surface2, shape: BoxShape.circle),
              child: Center(child: AppIcon(TablerIcon.chefHat, size: 20, color: p.inkMuted)),
            ),
            const SizedBox(width: 10),
            Text(t.activitySomeone, style: style),
          ],
        ),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        onTap: () => context.push('/u/${who.handle}'),
        borderRadius: BorderRadius.circular(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserAvatar(
                name: who.displayName,
                url: who.avatarUrl,
                defaultAvatar: who.defaultAvatar,
                size: 36,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  who.displayName,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
