import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../app/durations.dart';
import '../../app/empty_state.dart';
import '../../app/layout.dart';
import '../../app/motion_widgets.dart';
import '../../app/palette.dart';
import '../../app/photo_sheet.dart';
import '../../app/steam_loader.dart';
import '../../app/toasts.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../activity/activity_repository.dart';
import '../activity/activity_screen.dart' show ChatBubble, ChatDayDivider;
import '../activity/chat.dart';
import '../auth/session.dart';
import '../collections/collections_repository.dart';
import '../collections/collections_screen.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import '../settings/activity_visibility_picker.dart';
import 'comments_screen.dart' show textDirectionOf;
import 'profile_header.dart';

/// A profile's tabs. Collections show only when they have some; activity only when the viewer
/// may at least know it is there.
enum ProfileTab { recipes, collections, activity }

/// What the viewer gets on someone's activity tab.
enum ActivityAccess {
  /// The tab with their activity.
  open,

  /// A tab with a locked card: only their followers may read it.
  locked,

  /// No tab: they post as "someone", so nothing is listed under their name.
  hidden,
}

/// Whether the viewer may read a member's activity, from that member's setting. Blocks are the
/// server's to enforce; it answers as if the profile were not there.
ActivityAccess activityAccess({
  required bool me,
  required ActivityVisibility visibility,
  required bool following,
}) {
  if (me) return ActivityAccess.open;
  return switch (visibility) {
    ActivityVisibility.public => ActivityAccess.open,
    ActivityVisibility.followers => following ? ActivityAccess.open : ActivityAccess.locked,
    ActivityVisibility.anonymous => ActivityAccess.hidden,
  };
}

/// The recipe a profile puts first, wide: their most liked, once they have at least four and it
/// has a photo and a like. Null otherwise, and the grid starts straight away.
RecipeCardData? pickFeatured(List<RecipeCardData> recipes) {
  if (recipes.length < 4) return null;
  final best = recipes.reduce((a, b) => b.likes > a.likes ? b : a);
  return best.likes > 0 && best.coverUrl != null ? best : null;
}

/// A profile laid out like the recipe page: a photo at the top (their banner, or the covers of
/// their recipes) with a round-cornered sheet sliding up over it, the header on the sheet, then
/// tabs for their recipes, collections and activity (docs/design.md, "Profile").
class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({
    super.key,
    required this.handle,
    required this.author,
    required this.header,
    required this.recipeCount,
    required this.activity,
    this.bannerUrl,
    this.collections = const [],
    this.me = false,
    this.lockedAction,
    this.emptyRecipesBody,
    this.topBar,
  });

  final String handle;
  final Author author;
  final ProfileHeader header;
  final int recipeCount;
  final ActivityAccess activity;
  final String? bannerUrl;
  final List<CollectionInfo> collections;

  /// The viewer's own profile: its activity tab says who sees it, with a way to change that.
  final bool me;

  /// On the locked activity card, the way in: a follow button.
  final Widget? lockedAction;
  final String? emptyRecipesBody;

  /// The floating buttons over the photo, put last in the stack.
  final Widget? topBar;

  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  final _scroll = ScrollController();
  var _tab = ProfileTab.recipes;
  late final _recipes = _Pager<RecipeCardData>(
    (cursor) => ref.read(recipeRepositoryProvider).byAuthor(widget.handle, cursor: cursor),
    (r) => r.id,
  );
  late final _activity = _Pager<ActivityItem>(
    (cursor) => ref.read(activityRepositoryProvider).ofUser(widget.author.id, cursor: cursor),
    (i) => i.id,
  );
  final _shown = <String>{};
  double _photoHeight = 0;
  var _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load(_recipes);
  }

  @override
  void didUpdateWidget(ProfileView old) {
    super.didUpdateWidget(old);
    if (old.activity == widget.activity) return;
    // Following them opens their activity, unfollowing locks it again.
    if (widget.activity != ActivityAccess.open) {
      _activity.reset();
      _activity.started = false;
    } else if (_tab == ProfileTab.activity && !_activity.started) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load(_activity);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_photoHeight > 0) {
      final collapsed = scrollOffset(_scroll) > _photoHeight * 0.75;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    }
    if (_scroll.hasClients && _scroll.position.extentAfter < 800) {
      final pager = _pagerFor(_tab);
      if (pager != null) _load(pager);
    }
  }

  _Pager? _pagerFor(ProfileTab tab) => switch (tab) {
    ProfileTab.recipes => _recipes,
    ProfileTab.activity when widget.activity == ActivityAccess.open => _activity,
    _ => null,
  };

  Future<void> _load(_Pager pager) async {
    if (pager.loading || pager.done) return;
    setState(() {
      pager.loading = true;
      pager.error = null;
    });
    try {
      await pager.more();
    } catch (error) {
      pager.error = error;
    } finally {
      pager.loading = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _refresh() async {
    final pager = _pagerFor(_tab);
    if (pager == null) return;
    setState(pager.reset);
    await _load(pager);
  }

  void _select(ProfileTab tab) {
    setState(() => _tab = tab);
    final pager = _pagerFor(tab);
    if (pager != null && !pager.started) _load(pager);
  }

  List<ProfileTab> get _tabs => [
    ProfileTab.recipes,
    if (widget.collections.isNotEmpty) ProfileTab.collections,
    if (widget.activity != ActivityAccess.hidden) ProfileTab.activity,
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final tabs = _tabs;
    // A tab that went away (they hid their activity, or their last collection) falls back.
    final tab = tabs.contains(_tab) ? _tab : ProfileTab.recipes;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final canPop = Navigator.of(context).canPop();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: !_collapsed || dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: LayoutBuilder(
        builder: (context, box) {
          final height = math.min(box.maxWidth * 0.66, 340.0);
          _photoHeight = height;
          final width = math.min(box.maxWidth, maxContentWidth);
          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: height,
                child: FadingPhoto(
                  scroll: _scroll,
                  height: height,
                  child: _ProfilePhoto(bannerUrl: widget.bannerUrl, recipes: _recipes.items),
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxContentWidth),
                  child: RefreshIndicator(
                    edgeOffset: MediaQuery.paddingOf(context).top,
                    onRefresh: _refresh,
                    child: CustomScrollView(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: SizedBox(height: height - photoSheetOverlap)),
                        PhotoSheet(
                          scroll: _scroll,
                          height: height,
                          slivers: [
                            SliverToBoxAdapter(child: widget.header),
                            if (tabs.length > 1)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                                  child: AppSegmented<ProfileTab>(
                                    value: tab,
                                    options: [for (final option in tabs) _option(t, option)],
                                    onChanged: _select,
                                  ),
                                ),
                              ),
                            ...switch (tab) {
                              ProfileTab.recipes => _recipeSlivers(t, width),
                              ProfileTab.collections => _collectionSlivers(),
                              ProfileTab.activity => _activitySlivers(t, p),
                            },
                            SliverToBoxAdapter(child: _footer(t)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: PhotoSheetTitleBar(
                  scroll: _scroll,
                  height: height,
                  title: widget.author.displayName,
                  direction: Directionality.of(context),
                  backRoom: canPop,
                  menuRoom: widget.topBar != null,
                ),
              ),
              ?widget.topBar,
            ],
          );
        },
      ),
    );
  }

  (ProfileTab, String, Widget?) _option(AppLocalizations t, ProfileTab tab) => switch (tab) {
    ProfileTab.recipes => (tab, t.profileRecipesTab(widget.recipeCount), null),
    ProfileTab.collections => (tab, t.profileCollectionsTab(widget.collections.length), null),
    ProfileTab.activity => (
      tab,
      t.profileActivityTab,
      widget.activity == ActivityAccess.locked ? const AppIcon(TablerIcon.lock, size: 16) : null,
    ),
  };

  /// Loading, an error with a retry, or just room under the last item for the floating bar
  /// and button.
  Widget _footer(AppLocalizations t) {
    final pager = _pagerFor(_tab);
    final bottom =
        24 +
        MediaQuery.paddingOf(context).bottom +
        ((Scaffold.maybeOf(context)?.hasFloatingActionButton ?? false) ? 72 : 0);
    return Padding(
      padding: EdgeInsets.only(top: 12, bottom: bottom),
      child: Center(
        child: pager == null
            ? const SizedBox.shrink()
            : pager.loading
            ? const SteamLoader()
            : pager.error != null
            ? Column(
                children: [
                  Text(t.errorGeneric),
                  ShadButton.ghost(onPressed: () => _load(pager), child: Text(t.retry)),
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  List<Widget> _recipeSlivers(AppLocalizations t, double width) {
    final items = _recipes.items;
    if (items.isEmpty) {
      if (!_recipes.done) return const [];
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            art: EmptyArt.recipes,
            title: t.emptyRecipes,
            body: widget.emptyRecipesBody,
          ),
        ),
      ];
    }
    final featured = pickFeatured(items);
    final rest = featured == null ? items : items.where((r) => r.id != featured.id).toList();
    // Two columns on a phone, more as the screen widens; each card as tall as its square photo
    // and two lines of title and one of facts, at the reader's text size.
    const gap = 12.0;
    final inner = width - 32;
    final columns = math.max(2, (inner / 220).floor());
    final cell = (inner - gap * (columns - 1)) / columns;
    final scaler = MediaQuery.textScalerOf(context);
    final extent = cell + 10 + scaler.scale(15) * 1.35 * 2 + 6 + scaler.scale(13) * 1.5 + 4;
    return [
      if (featured != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, gap),
            child: FeaturedRecipeCard(recipe: featured),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 16,
            crossAxisSpacing: gap,
            mainAxisExtent: extent,
          ),
          itemCount: rest.length,
          itemBuilder: (context, index) {
            final recipe = rest[index];
            return FadeInOnce(
              key: ValueKey(recipe.id),
              animate: _shown.add(recipe.id),
              child: ProfileRecipeCard(recipe: recipe),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _collectionSlivers() => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.88,
        ),
        itemCount: widget.collections.length,
        itemBuilder: (_, i) =>
            CollectionCard(collection: widget.collections[i], showVisibility: false),
      ),
    ),
  ];

  List<Widget> _activitySlivers(AppLocalizations t, AppPalette p) {
    if (widget.activity == ActivityAccess.locked) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: LockedActivityCard(name: widget.author.displayName, action: widget.lockedAction),
          ),
        ),
      ];
    }
    final viewer = widget.me ? ref.watch(sessionProvider).value : null;
    final items = _activity.items;
    // Newest first, as on the web: chatRows lays a feed out oldest first, so hand it the
    // oldest first and it comes back the other way round.
    final rows = chatRows(items.reversed.toList(), null);
    return [
      if (viewer != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ActivityWhoRow(visibility: viewer.activityVisibility),
          ),
        ),
      if (items.isEmpty && _activity.done)
        SliverToBoxAdapter(
          child: EmptyState(
            art: EmptyArt.recipes,
            title: t.profileNoActivity,
            body: widget.me ? t.profileNoActivityMine : null,
          ),
        ),
      SliverPadding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
        sliver: SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) => switch (rows[index]) {
            ChatDay(:final day) => ChatDayDivider(day: day),
            final ChatMessage row => FadeInOnce(
              key: ValueKey('a${row.item.id}'),
              animate: _shown.add('a${row.item.id}'),
              child: ChatBubble(message: row, showAuthor: false),
            ),
          },
        ),
      ),
    ];
  }
}

/// One list that loads a page at a time.
class _Pager<T> {
  _Pager(this._fetch, this._id);
  final Future<Paged<T>> Function(String? cursor) _fetch;
  final String Function(T) _id;

  final items = <T>[];
  String? _cursor;
  bool started = false;
  bool loading = false;
  bool done = false;
  Object? error;

  Future<void> more() async {
    started = true;
    final page = await _fetch(_cursor);
    final seen = items.map(_id).toSet();
    items.addAll(page.items.where((i) => !seen.contains(_id(i))));
    _cursor = page.nextCursor;
    done = page.nextCursor == null;
  }

  void reset() {
    items.clear();
    _cursor = null;
    done = false;
    error = null;
  }
}

/// The photo at the top of a profile: their banner; without one, the covers of up to three of
/// their recipes side by side; without those, a warm wash with a chef's hat.
class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({required this.bannerUrl, required this.recipes});
  final String? bannerUrl;
  final List<RecipeCardData> recipes;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final banner = bannerUrl;
    if (banner != null && banner.isNotEmpty) {
      return ColoredBox(
        color: p.surface2,
        child: RecipeImage(banner, semanticLabel: t.bannerAlt),
      );
    }
    final covers = [
      for (final r in recipes)
        if (r.coverUrl != null) r.coverUrl!,
    ].take(3).toList();
    if (covers.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [p.accentSoft, p.surface2],
          ),
        ),
        child: Center(
          child: AppIcon(TablerIcon.chefHat, size: 72, color: p.accent.withValues(alpha: 0.35)),
        ),
      );
    }
    return ColoredBox(
      color: p.bg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, url) in covers.indexed) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: ColoredBox(
                color: p.surface2,
                child: RecipeImage(url, semanticLabel: ''),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A recipe on a profile: a square photo with its time on it, the title, then its rating and
/// how many people made it.
class ProfileRecipeCard extends StatelessWidget {
  const ProfileRecipeCard({super.key, required this.recipe});
  final RecipeCardData recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final minutes = recipe.totalMinutes;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/r/${recipe.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: p.surface2,
                      child: recipe.coverUrl == null
                          ? Center(child: AppIcon(TablerIcon.soup, size: 40, color: p.inkMuted))
                          : RecipeImage(recipe.coverUrl!, semanticLabel: ''),
                    ),
                    if (minutes != null)
                      PositionedDirectional(
                        start: 8,
                        bottom: 8,
                        child: _PhotoPill(icon: TablerIcon.clock, label: formatMinutes(t, minutes)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              recipe.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: textDirectionOf(recipe.title),
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 15,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            _RecipeFacts(recipe: recipe, color: p.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// The rating and the cooked count, on one line; nothing when there is neither.
class _RecipeFacts extends StatelessWidget {
  const _RecipeFacts({required this.recipe, required this.color, this.starColor});
  final RecipeCardData recipe;
  final Color color;
  final Color? starColor;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final style = TextStyle(fontSize: 13, color: color, height: 1.4);
    final rating = recipe.rating;
    return Row(
      children: [
        if (rating != null) ...[
          AppIcon(TablerIcon.starFilled, size: 14, color: starColor ?? p.accent),
          const SizedBox(width: 3),
          Text(rating.toStringAsFixed(1), style: style.copyWith(fontWeight: FontWeight.w600)),
          if (recipe.cooked > 0) const SizedBox(width: 10),
        ],
        if (recipe.cooked > 0)
          Flexible(
            child: Text(
              t.profileCookedCount(recipe.cooked),
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

/// A small label on a photo, readable on any picture.
class _PhotoPill extends StatelessWidget {
  const _PhotoPill({required this.icon, required this.label});
  final TablerIcon icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: 14, color: p.ink),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Their most liked recipe, wide across the top of the grid, its title on the photo.
class FeaturedRecipeCard extends StatelessWidget {
  const FeaturedRecipeCard({super.key, required this.recipe});
  final RecipeCardData recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    return Semantics(
      button: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: p.surface2,
                child: RecipeImage(recipe.coverUrl!, semanticLabel: ''),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1],
                    colors: [Color(0x00000000), Color(0xB3000000)],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: _PhotoPill(icon: TablerIcon.heartFilled, label: t.profileMostLoved),
              ),
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: textDirectionOf(recipe.title),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _RecipeFacts(
                      recipe: recipe,
                      color: Colors.white.withValues(alpha: 0.9),
                      starColor: Colors.white,
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: () => context.push('/r/${recipe.id}')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// On your own activity tab: who sees it, and a way to change that.
class ActivityWhoRow extends ConsumerWidget {
  const ActivityWhoRow({super.key, required this.visibility});
  final ActivityVisibility visibility;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.activityVisibilityTitle,
                style: Theme.of(sheet).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Consumer(
                builder: (context, ref, _) => ActivityVisibilityPicker(
                  value: ref.watch(sessionProvider).value?.activityVisibility ?? visibility,
                  onChanged: (picked) async {
                    try {
                      await ref.read(sessionProvider.notifier).setActivityVisibility(picked);
                      if (sheet.mounted) Navigator.of(sheet).pop();
                    } catch (_) {
                      toaster.error(t.errorGeneric);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(color: p.surface2, borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
        child: Row(
          children: [
            AppIcon(TablerIcon.eye, size: 18, color: p.inkSoft),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                t.profileActivityWho(visibility.name),
                style: TextStyle(fontSize: 14, color: p.inkSoft),
              ),
            ),
            AppLink(label: t.profileActivityChange, onTap: () => _change(context, ref)),
          ],
        ),
      ),
    );
  }
}

/// In place of someone's activity when only their followers may read it.
class LockedActivityCard extends StatelessWidget {
  const LockedActivityCard({super.key, required this.name, this.action});
  final String name;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
              child: Center(child: AppIcon(TablerIcon.lock, size: 26, color: p.accent)),
            ),
            const SizedBox(height: 14),
            Text(
              t.profileActivityLockedTitle(name),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              t.profileActivityLockedBody(name),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft, height: 1.45),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              SizedBox(width: 200, child: action),
            ],
          ],
        ),
      ),
    );
  }
}
