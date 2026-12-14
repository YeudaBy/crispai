import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../app/user_avatar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../activity/activity_screen.dart' show activityWhen;
import '../auth/session.dart';
import '../saved/saved_screen.dart' show SignedOutPrompt;
import '../social/comments_screen.dart' show textDirectionOf;
import 'notifications_repository.dart';

/// The notifications inbox: newest first, unread ones marked with a dot, a page at a time. The
/// same list as the website's /notifications. Opening a row marks it read; "mark all as read"
/// clears the rest. Signed out, it asks people to sign in.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _items = <InboxItem>[];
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
    if (_loading || _done || ref.read(sessionProvider).value == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref.read(notificationsRepositoryProvider).list(cursor: _cursor);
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
      _cursor = null;
      _done = false;
    });
    ref.invalidate(unreadCountProvider);
    await _more();
  }

  void _markLocally(bool Function(InboxItem) which) {
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        if (which(_items[i])) _items[i] = _items[i].copyWith(read: true);
      }
    });
  }

  Future<void> _markAll() async {
    final before = List.of(_items);
    _markLocally((_) => true);
    try {
      await ref.read(notificationsRepositoryProvider).markRead();
      ref.invalidate(unreadCountProvider);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _items
          ..clear()
          ..addAll(before),
      );
      AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
    }
  }

  Future<void> _open(InboxItem item) async {
    if (!item.read) {
      _markLocally((i) => i.id == item.id);
      // Fire and forget: a failed mark only leaves the dot for next time.
      ref
          .read(notificationsRepositoryProvider)
          .markRead(ids: [item.id])
          .then((_) => ref.invalidate(unreadCountProvider), onError: (_) {});
    }
    final location = item.location;
    if (location != null && mounted) await context.push(location);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    if (ref.watch(sessionProvider).value == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.inboxTitle)),
        body: SignedOutPrompt(message: t.inboxSignedOut),
      );
    }
    final anyUnread = _items.any((i) => !i.read);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: Text(t.inboxTitle),
        actions: [
          if (anyUnread)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ShadButton.ghost(onPressed: _markAll, child: Text(t.inboxMarkAll)),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_items.isEmpty && !_loading && _error == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: EmptyState(
                    art: EmptyArt.notifications,
                    title: t.inboxEmptyTitle,
                    body: t.inboxEmptyBody,
                  ),
                ),
              ),
            if (_items.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(kRadius),
                      border: Border.all(color: p.line),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(kRadius),
                      child: Column(
                        children: [
                          for (var i = 0; i < _items.length; i++) ...[
                            if (i > 0) Divider(height: 1, thickness: 1, color: p.line),
                            InboxRow(
                              key: ValueKey(_items[i].id),
                              item: _items[i],
                              now: now,
                              onTap: () => _open(_items[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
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
                      : !_done
                      ? ShadButton.outline(onPressed: _more, child: Text(t.loadMore))
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sentence a notification reads as, the website's wording.
String inboxText(AppLocalizations t, InboxItem item) {
  final name = item.actor?.displayName ?? t.inboxSomeone;
  // Isolated, so an English title keeps its own order inside the Hebrew sentence.
  final title = '\u2068${item.recipeTitle ?? ''}\u2069';
  return switch (item.kind) {
    InboxKind.follow => t.inboxFollow(name),
    InboxKind.like => t.inboxLike(name, title),
    InboxKind.comment => t.inboxComment(name, title),
    InboxKind.reply => t.inboxReply(name, title),
    InboxKind.fork => t.inboxFork(name, title),
    InboxKind.cooked => t.inboxCooked(name, title),
    InboxKind.announcement => item.title ?? t.inboxAnnouncement,
    InboxKind.mention || InboxKind.system => t.inboxSystem,
  };
}

/// One row: the person's avatar (or the Crispi mark for team messages), the sentence, the
/// comment or message underneath, and when. Unread rows have a dot and a bolder line.
class InboxRow extends StatelessWidget {
  const InboxRow({super.key, required this.item, required this.now, required this.onTap});
  final InboxItem item;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final actor = item.actor;
    final detail = item.kind == InboxKind.announcement ? item.body : item.excerpt;
    final sentence = inboxText(t, item);
    return Semantics(
      button: item.location != null,
      label: item.read ? null : t.inboxUnread,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (actor != null)
                  UserAvatar(
                    name: actor.displayName,
                    url: actor.avatarUrl,
                    defaultAvatar: actor.defaultAvatar,
                    size: 36,
                  )
                else
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
                    child: Center(child: AppIcon(TablerIcon.chefHat, size: 20, color: p.accent)),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sentence,
                        style: text.bodyLarge?.copyWith(
                          color: p.ink,
                          fontWeight: item.read ? FontWeight.w400 : FontWeight.w500,
                        ),
                      ),
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.kind == InboxKind.announcement ? detail : '“$detail”',
                          textDirection: textDirectionOf(detail),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(color: p.inkMuted),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        activityWhen(t, now, item.createdAt),
                        style: text.bodySmall?.copyWith(color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
                if (!item.read)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8, top: 8),
                    child: ExcludeSemantics(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The bell in the home header: opens the inbox, with the number of unread notifications on a
/// small accent badge (99+ past that), like the website's header.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final label = unread > 0 ? t.inboxOpenUnread(unread) : t.inboxOpen;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: () async {
          await context.push('/notifications');
          ref.invalidate(unreadCountProvider);
        },
        radius: 24,
        child: SizedBox.square(
          dimension: kControlHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AppIcon(TablerIcon.bell, color: p.inkSoft),
              if (unread > 0)
                PositionedDirectional(
                  top: 8,
                  end: 6,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: p.bg, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: TextStyle(
                        color: p.accentInk,
                        fontSize: 11,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
