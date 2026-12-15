import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/motion_widgets.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart' show kControlHeight;
import '../../app/user_avatar.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/domain.dart' show Author;
import '../social/comments_screen.dart' show textDirectionOf;
import '../social/reactions.dart';
import 'activity_repository.dart';
import 'chat.dart';
import 'chat_group.dart';

/// "What's cooking?" as a group chat: what people made, published and commented on, each as a
/// message, the newest at the bottom. Signed in, it opens on the people you follow; the group's
/// details (tap the top bar) switch to everyone. Signed out, it shows everyone. The same chat as
/// the website's /feed.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key, this.everyone = false});

  /// Opens on everyone even when signed in, as the home page's preview does.
  final bool everyone;

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  late ActivityScope? _picked = widget.everyone ? ActivityScope.everyone : null;

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(sessionProvider).value != null;
    final scope = signedIn ? (_picked ?? ActivityScope.following) : ActivityScope.everyone;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: GroupHeader(
          scope: scope,
          onTap: () async {
            final picked = await context.push<ActivityScope>('/activity/info', extra: scope);
            if (picked != null && mounted) setState(() => _picked = picked);
          },
        ),
      ),
      body: _ActivityList(key: ValueKey(scope), scope: scope),
    );
  }
}

/// One tab, as a group chat: the newest message at the bottom, earlier ones load as you scroll
/// up, and pulling up at the bottom fetches what's new.
class _ActivityList extends ConsumerStatefulWidget {
  const _ActivityList({super.key, required this.scope});
  final ActivityScope scope;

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
      _cursor = null;
      _done = false;
    });
    await _more();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final following = widget.scope == ActivityScope.following;
    if (_items.isEmpty && !_loading && _error == null) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            art: EmptyArt.recipes,
            title: following ? t.activityEmptyFollowing : t.activityEmptyEveryone,
            body: following ? t.activityEmptyFollowingBody : t.activityEmptyEveryoneBody,
          ),
        ),
      );
    }
    final viewerId = ref.watch(sessionProvider).value?.id;
    final rows = chatRows(_items, viewerId);
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(color: p.inkMuted);
    return ChatWallpaper(
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                // Bottom to top: it opens on the newest message, and earlier ones are added above.
                reverse: true,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    // Bubbles hug the start edge, with more room on the far side.
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 8, 16, 4),
                    sliver: SliverList.builder(
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        if (index >= rows.length - 3 && !_done && _error == null) {
                          WidgetsBinding.instance.addPostFrameCallback((_) => _more());
                        }
                        final row = rows[rows.length - 1 - index];
                        return switch (row) {
                          ChatDay(:final day) => ChatDayDivider(day: day),
                          ChatMessage() => FadeInOnce(
                            key: ValueKey(row.item.id),
                            animate: _shown.add(row.item.id),
                            child: ChatBubble(message: row),
                          ),
                        };
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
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
                            : _done
                            ? _Pill(child: Text(t.activityChatStart, style: muted))
                            : const SizedBox(height: kControlHeight),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: chatBubble(p),
              border: Border(top: BorderSide(color: p.line)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + MediaQuery.paddingOf(context).bottom),
              child: Text(t.activityHowToPost, style: muted, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}

/// The chat's wall: quiet, and darker than the bubbles in the dark, the way chat apps do it.
Color chatWall(AppPalette p) => p.brightness == Brightness.dark ? p.bg : p.surface2;

/// The chat's wall with its wallpaper: faint kitchen doodles in the avatars' line style
/// (packages/chat-pattern), tiled behind [child] and still while the messages scroll.
class ChatWallpaper extends StatelessWidget {
  const ChatWallpaper({super.key, required this.child});
  final Widget child;

  static const _tile = 480.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final doodle = p.ink.withValues(alpha: p.brightness == Brightness.dark ? 0.12 : 0.1);
    return ColoredBox(
      color: chatWall(p),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: ClipRect(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final across = (box.maxWidth / _tile).ceil();
                        final down = (box.maxHeight / _tile).ceil();
                        return Stack(
                          children: [
                            for (var i = 0; i < across; i++)
                              for (var j = 0; j < down; j++)
                                Positioned(
                                  left: i * _tile,
                                  top: j * _tile,
                                  width: _tile,
                                  height: _tile,
                                  child: SvgPicture.asset(
                                    'assets/patterns/chat.svg',
                                    width: _tile,
                                    height: _tile,
                                    colorFilter: ColorFilter.mode(doodle, BlendMode.srcIn),
                                  ),
                                ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Other people's bubbles; the viewer's own are [AppPalette.accentSoft].
Color chatBubble(AppPalette p) => p.brightness == Brightness.dark ? p.surface2 : p.surface;

class _Pill extends StatelessWidget {
  const _Pill({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: chatBubble(p),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 1, offset: Offset(0, 1))],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: child,
      ),
    );
  }
}

/// A day's divider: "today", "yesterday", the weekday, then the date.
class ChatDayDivider extends StatelessWidget {
  const ChatDayDivider({super.key, required this.day, this.now});
  final DateTime day;

  /// For tests; the phone's clock otherwise.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final label = chatDayLabel(t, now ?? DateTime.now(), day);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: _Pill(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: p.inkMuted, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }
}

/// "היום", "אתמול", the weekday within the week, then the date (with the year once it changes).
String chatDayLabel(AppLocalizations t, DateTime now, DateTime day) {
  final today = chatDay(now);
  final days = today.difference(day).inHours ~/ 24;
  if (days <= 0) return t.activityToday;
  if (days == 1) return t.activityYesterday;
  if (days < 6) return DateFormat.EEEE('he').format(day);
  if (day.year == today.year) return DateFormat.MMMMd('he').format(day);
  return DateFormat.yMMMMd('he').format(day);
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

/// One post in the group chat, as a message bubble. Other people's sit on the start side under
/// their name and avatar, the viewer's own on the other side. The first bubble of a run from one
/// person has a tail; the rest of the run hangs under it. Tapping the bubble opens the recipe.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    this.compact = false,
    this.showAuthor = true,
  });
  final ChatMessage message;

  /// Whether the bubble carries the poster's name and avatar. A profile's own activity tab
  /// leaves them out, since every message there is theirs.
  final bool showAuthor;

  /// A shorter, wide photo, for the preview on Home.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final text = theme.textTheme;
    final item = message.item;
    final own = message.own;
    final first = message.first;
    final actor = item.actor;
    final recipe = item.recipe;
    // A published recipe shows its cover; a cooked post only its own photo.
    final photo = item.photoUrl ?? (item.kind == ActivityKind.published ? recipe.coverUrl : null);
    // The recipe leads every message as a quote, so the words need not name it. A published
    // recipe with a cover is the exception: the cover and its title say it.
    final quote = item.kind != ActivityKind.published || photo == null;
    final words = switch (item.kind) {
      ActivityKind.cooked => item.text ?? t.activityMadeItNow,
      ActivityKind.commented => item.text,
      ActivityKind.published => item.text,
    };
    final showFrom =
        item.kind != ActivityKind.published && (actor == null || actor.id != recipe.author.id);
    final color = own ? p.accentSoft : chatBubble(p);
    const r = Radius.circular(16);
    final radius = BorderRadiusDirectional.only(
      topStart: first && !own ? Radius.zero : r,
      topEnd: first && own ? Radius.zero : r,
      bottomStart: r,
      bottomEnd: r,
    );
    void openRecipe() => context.push('/r/${recipe.id}');
    final width = MediaQuery.sizeOf(context).width;
    // The photo runs almost to the bubble's edge, as in a chat app; the words keep a margin.
    Widget inset(Widget child) =>
        Padding(padding: const EdgeInsets.symmetric(horizontal: 7), child: child);

    // A photo sets the bubble's width, as in a chat app, so it fills the bubble edge to edge.
    final photoWidth = (width * 0.7).clamp(0.0, 300.0);

    final bubble = ConstrainedBox(
      constraints: photo != null
          ? BoxConstraints.tightFor(width: photoWidth + 6)
          : BoxConstraints(maxWidth: (width * 0.74).clamp(0, 340), minWidth: 96),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(color: Color(0x17000000), blurRadius: 1, offset: Offset(0, 1)),
          ],
        ),
        child: Material(
          color: color,
          borderRadius: radius,
          child: InkWell(
            onTap: openRecipe,
            borderRadius: radius.resolve(Directionality.of(context)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 3, 3, 4),
              // As wide as its widest line, so the quote runs the bubble's full width.
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 3),
                    if (first && !own && showAuthor) ...[
                      inset(
                        ExcludeSemantics(
                          child: Text(
                            actor?.displayName ?? t.activitySomeone,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: actor == null
                                  ? p.inkMuted
                                  : nameColor(actor.id, theme.brightness),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    if (quote) ...[
                      inset(_RecipeQuote(recipe: recipe, showFrom: showFrom)),
                      const SizedBox(height: 6),
                    ],
                    if (photo != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: SizedBox(
                          width: photoWidth,
                          child: AspectRatio(
                            aspectRatio: compact ? 16 / 10 : 4 / 5,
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
                      const SizedBox(height: 6),
                    ],
                    if (item.kind == ActivityKind.published)
                      inset(
                        quote
                            ? Text(
                                t.activityPublishedNew,
                                style: text.bodyLarge?.copyWith(color: p.inkSoft),
                              )
                            : Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(text: '${t.activityPublished} '),
                                    // Isolated, so an English title keeps its own order in Hebrew.
                                    TextSpan(
                                      text: '\u2068${recipe.title}\u2069',
                                      style: TextStyle(color: p.ink, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                style: text.bodyLarge?.copyWith(color: p.inkSoft),
                              ),
                      ),
                    if (words != null && words.isNotEmpty)
                      inset(
                        Text(
                          words,
                          textDirection: textDirectionOf(words),
                          style: text.bodyLarge?.copyWith(color: p.ink),
                        ),
                      ),
                    inset(
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          DateFormat.Hm('he').format(item.createdAt.toLocal()),
                          style: text.labelSmall?.copyWith(
                            color: p.inkMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final withTail = first
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              bubble,
              PositionedDirectional(
                top: 0,
                start: own ? null : -7,
                end: own ? -7 : null,
                child: CustomPaint(
                  size: const Size(8, 13),
                  painter: _TailPainter(
                    color: color,
                    // The tail points away from the bubble.
                    pointsRight: (Directionality.of(context) == TextDirection.rtl) != own,
                  ),
                ),
              ),
            ],
          )
        : bubble;

    return Semantics(
      container: true,
      label: '${actor?.displayName ?? t.activitySomeone}: ',
      child: Padding(
        padding: EdgeInsets.only(bottom: message.last ? 10 : 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: own ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!own && showAuthor)
              SizedBox(
                width: kControlHeight,
                child: first ? _Avatar(actor: actor) : null,
              ),
            Flexible(
              child: !compact && item.targetId != null
                  ? BubbleReactions(
                      target: item.reactionTarget,
                      id: item.targetId!,
                      initial: item.reactions,
                      ownBubble: own,
                      child: withTail,
                    )
                  : withTail,
            ),
          ],
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter({required this.color, required this.pointsRight});
  final Color color;
  final bool pointsRight;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double v) => pointsRight ? v : size.width - v;
    final path = Path()
      ..moveTo(x(0), 0)
      ..lineTo(x(size.width), 0)
      ..cubicTo(x(4.5), 3.5, x(1), 8, x(0), size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color || old.pointsRight != pointsRight;
}

/// The avatar beside the first bubble of a run, a 48 dp link to their profile; or a chef's hat
/// for "someone".
class _Avatar extends StatelessWidget {
  const _Avatar({required this.actor});
  final Author? actor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final who = actor;
    if (who == null) {
      return Align(
        alignment: const AlignmentDirectional(-0.6, -1),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: chatBubble(p), shape: BoxShape.circle),
          child: Center(child: AppIcon(TablerIcon.chefHat, size: 18, color: p.inkMuted)),
        ),
      );
    }
    return Semantics(
      link: true,
      label: who.displayName,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/u/${who.handle}'),
        child: SizedBox(
          height: kControlHeight,
          child: Align(
            alignment: const AlignmentDirectional(-0.6, -1),
            child: UserAvatar(
              name: who.displayName,
              url: who.avatarUrl,
              defaultAvatar: who.defaultAvatar,
              size: 34,
            ),
          ),
        ),
      ),
    );
  }
}

/// The recipe a message is about, quoted inside the bubble like a link preview.
class _RecipeQuote extends StatelessWidget {
  const _RecipeQuote({required this.recipe, required this.showFrom});
  final ActivityRecipe recipe;

  /// Names the recipe's author, when it is someone else's.
  final bool showFrom;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final cover = recipe.coverUrl;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: BorderDirectional(start: BorderSide(color: p.accent, width: 3)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 12, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox.square(
              dimension: 44,
              child: ColoredBox(
                color: p.surface2,
                child: cover == null
                    ? Center(child: AppIcon(TablerIcon.soup, size: 20, color: p.inkMuted))
                    : RecipeImage(cover),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  recipe.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: textDirectionOf(recipe.title),
                  style: text.bodyMedium?.copyWith(color: p.ink, fontWeight: FontWeight.w500),
                ),
                if (showFrom)
                  Text(
                    t.activityFrom(recipe.author.displayName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: p.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
