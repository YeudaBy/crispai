import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/durations.dart';
import '../../app/feedback.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/motion_widgets.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/user_avatar.dart';
import '../../core/image_files.dart';
import '../../core/snapshot_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../activity/activity_repository.dart';
import '../activity/activity_screen.dart'
    show ChatBubble, ChatDayDivider, ChatWallpaper, chatBubble, chatWall;
import '../activity/chat.dart';
import '../auth/session.dart';
import '../auth/verify_banner.dart';
import '../library/offline_library.dart' show isOffline;
import '../notifications/notifications_screen.dart' show NotificationBell;
import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import '../search/category_row.dart';
import '../search/search_filters.dart';
import '../search/search_screen.dart';

/// The rows of recipes on the home page.
enum HomeRow { trending, quick, newest, following }

/// The quick row, and where its "all" link goes.
const _quickFilters = SearchFilters(maxMinutes: 30);

/// Rows painted from the device's copy in this app run. Their next build fetches fresh ones.
final _paintedFromDevice = <String>{};

/// Lets a test start as if the app had just opened.
@visibleForTesting
void forgetHomeSnapshots() => _paintedFromDevice.clear();

final _rowProvider = FutureProvider.family<List<RecipeCardData>, HomeRow>((ref, row) async {
  final repo = ref.watch(recipeRepositoryProvider);
  final viewer = ref.watch(sessionProvider).value;
  final snapshots = ref.watch(snapshotStoreProvider);
  final name = 'home-${row.name}-${viewer?.id ?? 'guest'}';
  // The first time in an app run, show the rows saved last time at once and fetch fresh ones
  // right after, so the home page doesn't open on a spinner.
  if (_paintedFromDevice.add(name)) {
    final saved = await snapshots.read(name, maxAge: const Duration(days: 7));
    final cards = _cardsFrom(saved);
    if (cards != null && cards.isNotEmpty) {
      Timer.run(() {
        try {
          ref.invalidateSelf();
        } on Object {
          // Gone already: the next build fetches fresh rows anyway.
        }
      });
      return cards;
    }
  }
  final page = switch (row) {
    HomeRow.trending => await repo.feed(Feed.trending),
    HomeRow.quick => await repo.search('', filters: _quickFilters),
    HomeRow.newest => await repo.feed(Feed.newest),
    HomeRow.following => viewer == null ? null : await repo.feed(Feed.following),
  };
  final items = page?.items ?? const <RecipeCardData>[];
  unawaited(snapshots.write(name, [for (final card in items) card.toJson()]));
  return items;
});

List<RecipeCardData>? _cardsFrom(Object? saved) {
  if (saved is! List) return null;
  try {
    return [for (final c in saved) RecipeCardData.fromJson((c as Map).cast<String, Object?>())];
  } on Object {
    return null; // An older format: wait for the network instead.
  }
}

/// "Good evening" by the hour of the day.
String greetingFor(AppLocalizations t, int hour) => switch (hour) {
  >= 5 && < 12 => t.greetingMorning,
  >= 12 && < 17 => t.greetingNoon,
  >= 17 && < 22 => t.greetingEvening,
  _ => t.greetingNight,
};

/// Home, in sections: a greeting, a search field with the bell, the categories as round tiles, quick
/// filters, then rows of recipes that scroll sideways around one big recipe of the week. Each
/// row's "all" link opens the full list. The layout is docs/design.md's "Home".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    final trending = ref.watch(_rowProvider(HomeRow.trending));
    final rows = {for (final row in HomeRow.values) row: ref.watch(_rowProvider(row))};
    // A new site with no published recipes at all.
    final nothingYet =
        (rows[HomeRow.trending]!.value?.isEmpty ?? false) &&
        (rows[HomeRow.newest]!.value?.isEmpty ?? false);

    Future<void> refresh() async {
      for (final row in HomeRow.values) {
        ref.invalidate(_rowProvider(row));
      }
      ref.invalidate(_chatPreviewProvider);
      await ref.read(_rowProvider(HomeRow.trending).future).catchError((_) => <RecipeCardData>[]);
    }

    final week = trending.value?.firstOrNull;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Header(viewer: viewer)),
              if (viewer != null && !viewer.emailVerified)
                const SliverToBoxAdapter(child: VerifyBanner()),
              SliverToBoxAdapter(child: _SearchPill(viewer: viewer)),
              const SliverToBoxAdapter(child: _Categories()),
              const SliverToBoxAdapter(child: _Moods()),
              if (trending.isLoading && !trending.hasValue)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: SteamLoader()),
                  ),
                )
              else if (trending.hasError && !trending.hasValue)
                SliverToBoxAdapter(
                  child: _RowError(onRetry: refresh, offline: isOffline(trending.error!)),
                )
              else if (nothingYet)
                const SliverToBoxAdapter(child: _NothingYet())
              else ...[
                // The same order as the website's home (docs/design.md, "Home").
                _RowSection(
                  title: t.homeQuick,
                  icon: TablerIcon.quick,
                  recipes: rows[HomeRow.quick]!,
                  allLink: _quickFilters.link,
                ),
                if (week != null) SliverToBoxAdapter(child: _RecipeOfTheWeek(recipe: week)),
                const SliverToBoxAdapter(child: _ChatPreview()),
                if (viewer != null)
                  _RowSection(
                    title: t.homeFollowing,
                    icon: TablerIcon.following,
                    recipes: rows[HomeRow.following]!,
                    allLink: '/feed/${Feed.following.name}',
                  ),
                _RowSection(
                  title: t.homeTrending,
                  icon: TablerIcon.trending,
                  // The recipe of the week is the first trending recipe; the row starts after it.
                  recipes: rows[HomeRow.trending]!.whenData((r) => r.skip(1).toList()),
                  allLink: '/feed/${Feed.trending.name}',
                ),
                _RowSection(
                  title: t.homeNewest,
                  icon: TablerIcon.newest,
                  recipes: rows[HomeRow.newest]!,
                  allLink: '/feed/${Feed.newest.name}',
                ),
              ],
              // Clear the floating navigation bar.
              SliverToBoxAdapter(
                child: SizedBox(height: 96 + MediaQuery.paddingOf(context).bottom),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The top of home: the greeting, then the search field with the notifications bell beside it.
/// No app-name row: the bottom bar already has the profile tab, and settings and the cooking
/// chat live under it.
class _Header extends StatelessWidget {
  const _Header({required this.viewer});
  final Viewer? viewer;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final greeting = greetingFor(t, DateTime.now().hour);
    final name = viewer?.displayName.trim().split(RegExp(r'\s+')).first ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty ? greeting : t.greetingNamed(greeting, name),
            style: text.bodyLarge?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 2),
          Semantics(
            header: true,
            child: Text(
              t.homeTitle,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600, color: p.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Looks like a search field and opens the search tab. The bell sits beside it when signed in,
/// a sign-in button when not.
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.viewer});
  final Viewer? viewer;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: t.homeSearch,
              excludeSemantics: true,
              child: PressScale(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  AppFeedback.tick();
                  context.go('/search');
                },
                child: Ink(
                  height: 48,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.lineStrong),
                  ),
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 20),
                  child: Row(
                    children: [
                      AppIcon(TablerIcon.search, size: 20, color: p.inkMuted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.homeSearch,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.inkMuted, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (viewer != null)
            const NotificationBell()
          else
            ShadButton.ghost(
              enabled: true,
              onPressed: () => context.push('/login'),
              child: Text(t.signIn),
            ),
        ],
      ),
    );
  }
}

class _Categories extends ConsumerWidget {
  const _Categories();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(taxonomyProvider).value?.categories;
    if (categories == null || categories.isEmpty) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: CategoryRow(
        options: [for (final c in categories) (c.value, c.label)],
        // Nothing is picked on home: every tile opens the search tab.
        value: '',
        anyLabel: t.homeSeeAll,
        round: true,
        onChanged: (slug) =>
            context.go(slug == null ? '/search' : SearchFilters(category: slug).link),
      ),
    );
  }
}

/// Quick filters in words people use ("half an hour and done"), each a search link.
class _Moods extends StatelessWidget {
  const _Moods();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final moods = [
      (t.moodQuick, _quickFilters),
      (t.moodEasy, const SearchFilters(difficulty: Difficulty.easy)),
      (t.moodVegetarian, const SearchFilters(diets: {'vegetarian'})),
      (t.moodGlutenFree, const SearchFilters(diets: {'gluten_free'})),
    ];
    return SizedBox(
      height: kControlHeight + 8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: moods.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (label, filters) = moods[i];
          return Semantics(
            button: true,
            child: PressScale(
              borderRadius: BorderRadius.circular(999),
              onTap: () {
                AppFeedback.tick();
                context.go(filters.link);
              },
              child: Ink(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.line),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(label, style: TextStyle(color: p.ink, fontSize: 14)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A titled row of recipe cards that scrolls sideways, with an "all" link. Hidden when the row
/// has nothing in it.
/// The end of the "what's cooking" chat, for the home page.
final _chatPreviewProvider = FutureProvider<List<ActivityItem>>((ref) async {
  ref.watch(sessionProvider.select((s) => s.value?.id));
  final page = await ref.watch(activityRepositoryProvider).feed(ActivityScope.everyone, limit: 4);
  return page.items;
});

/// The last few messages of "what's cooking", the way a chat app shows the end of a conversation,
/// with the whole chat one tap away. Nothing at all while it loads, fails or is empty.
class _ChatPreview extends ConsumerWidget {
  const _ChatPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final items = ref.watch(_chatPreviewProvider).value;
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    final rows = chatRows(items, ref.watch(sessionProvider).value?.id);
    void open() => context.push('/activity?tab=everyone');
    return FadeInOnce(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(title: t.activityTitle, icon: TablerIcon.flame),
          const SizedBox(height: 4),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: chatWall(p),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChatWallpaper(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final row in rows)
                          switch (row) {
                            ChatDay(:final day) => ChatDayDivider(day: day),
                            ChatMessage() => ChatBubble(message: row, compact: true),
                          },
                      ],
                    ),
                  ),
                ),
                Material(
                  color: chatBubble(p),
                  child: InkWell(
                    onTap: open,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: kControlHeight),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: p.line)),
                      ),
                      child: Text(
                        t.activityOpenChat,
                        style: TextStyle(color: p.accent, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled row of recipes as a Material 3 multi-browse carousel: tall cards, the first ones
/// big and the later ones cropped narrower, shrinking further as they scroll off.
class _RowSection extends StatelessWidget {
  const _RowSection({
    required this.title,
    required this.icon,
    required this.recipes,
    required this.allLink,
  });

  final String title;
  final TablerIcon icon;
  final AsyncValue<List<RecipeCardData>> recipes;
  final String allLink;

  /// Big, medium, small: on a phone about 165, 100 and 65 px wide.
  static const _weights = [5, 3, 2];

  @override
  Widget build(BuildContext context) {
    final items = recipes.value;
    if (items != null && items.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    if (items == null && recipes.hasError) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(title: title, icon: icon, allLink: allLink),
          SizedBox(
            height: 240 * scale,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CarouselView.weighted(
                flexWeights: _weights,
                itemSnapping: true,
                enableSplash: false,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                backgroundColor: AppPalette.of(Theme.of(context).brightness).surface2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius * 2)),
                children: items == null
                    ? [for (var i = 0; i < 4; i++) const _CardSkeleton()]
                    : [
                        for (final recipe in items)
                          FadeInOnce(
                            key: ValueKey(recipe.id),
                            child: _RowCard(recipe: recipe),
                          ),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A section's title with its small icon, and a thin arrow at the end of the line that opens
/// the whole list. The arrow points the way the page reads, so left in Hebrew.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon, this.allLink});
  final String title;
  final TablerIcon icon;
  final String? allLink;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final link = allLink;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16, 20, link == null ? 16 : 4, 4),
      child: Row(
        children: [
          AppIcon(icon, size: 22, color: p.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600, color: p.ink),
              ),
            ),
          ),
          if (link != null)
            IconButton(
              tooltip: t.homeSeeAllLabel(title),
              onPressed: () => link.startsWith('/search') ? context.go(link) : context.push(link),
              icon: AppIcon(
                rtl ? TablerIcon.arrowNarrowLeft : TablerIcon.arrowNarrowRight,
                size: 26,
                color: p.inkSoft,
              ),
            ),
        ],
      ),
    );
  }
}

/// One carousel card: the photo fills it, with the title and the time · difficulty on a dark
/// fade at the bottom. The words fade out as the card narrows, so a cropped card is just a photo.
class _RowCard extends StatelessWidget {
  const _RowCard({required this.recipe});
  final RecipeCardData recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final details = [
      if (recipe.totalMinutes != null) formatMinutes(t, recipe.totalMinutes!),
      if (recipe.difficulty != null) difficultyLabel(t, recipe.difficulty!),
    ].join(' · ');
    final subtitle = details.isEmpty ? recipe.author.displayName : details;
    return Semantics(
      button: true,
      label: '${recipe.title}, $subtitle',
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Cover(recipe.coverUrl),
          LayoutBuilder(
            builder: (context, box) {
              // Fully shown from 140 px wide, gone below 100.
              final shown = ((box.maxWidth - 100) / 40).clamp(0.0, 1.0);
              if (shown == 0) return const SizedBox.shrink();
              return Opacity(
                opacity: shown,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.45, 1],
                      colors: [
                        Colors.black.withValues(alpha: 0),
                        Colors.black.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () {
                AppFeedback.tick();
                context.push('/r/${recipe.id}');
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The trending feed's top recipe, drawn large between the rows.
class _RecipeOfTheWeek extends StatelessWidget {
  const _RecipeOfTheWeek({required this.recipe});
  final RecipeCardData recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final details = [
      recipe.author.displayName,
      if (recipe.totalMinutes != null) formatMinutes(t, recipe.totalMinutes!),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Semantics(
        container: true,
        child: PressScale(
          borderRadius: BorderRadius.circular(kRadius),
          onTap: () => context.push('/r/${recipe.id}'),
          child: Ink(
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(kRadius),
              border: Border.all(color: p.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(kRadius - 1)),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _Cover(recipe.coverUrl, iconSize: 64),
                        PositionedDirectional(
                          top: 12,
                          start: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.accent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              t.homeWeek,
                              style: TextStyle(
                                color: p.accentInk,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: p.ink),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          UserAvatar(
                            name: recipe.author.displayName,
                            url: recipe.author.avatarUrl,
                            defaultAvatar: recipe.author.defaultAvatar,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              details,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, color: p.inkMuted),
                            ),
                          ),
                          if (recipe.likes > 0) ...[
                            AppIcon(TablerIcon.heart, size: 16, color: p.inkMuted),
                            const SizedBox(width: 4),
                            Text('${recipe.likes}', style: TextStyle(color: p.inkMuted)),
                          ],
                        ],
                      ),
                    ],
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

class _Cover extends StatelessWidget {
  const _Cover(this.url, {this.iconSize = 40});
  final String? url;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    if (url == null) {
      return ColoredBox(
        color: p.surface2,
        child: Center(
          child: AppIcon(TablerIcon.soup, size: iconSize, color: p.inkMuted.withValues(alpha: 0.5)),
        ),
      );
    }
    return ColoredBox(
      color: p.surface2,
      child: RecipeImage(url!, semanticLabel: ''),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    // The carousel paints the empty card in the surface colour; nothing to add.
    return const ExcludeSemantics(child: SizedBox.expand());
  }
}

class _NothingYet extends StatelessWidget {
  const _NothingYet();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return EmptyState(
      art: EmptyArt.recipes,
      title: t.homeEmptyTitle,
      body: t.homeEmptyBody,
      action: ShadButton(
        enabled: true,
        onPressed: () => context.push('/drafts'),
        leading: const AppIcon(TablerIcon.pencil, size: 18),
        child: Text(t.newRecipe),
      ),
    );
  }
}

class _RowError extends StatelessWidget {
  const _RowError({required this.onRetry, this.offline = false});
  final Future<void> Function() onRetry;

  /// No network: point to the book on the phone, which opens without one.
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(offline ? t.bookOffline : t.errorGeneric, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              if (offline)
                ShadButton(
                  onPressed: () => context.go('/saved?view=book'),
                  child: Text(t.bookOfflineAction),
                ),
              ShadButton.ghost(enabled: true, onPressed: onRetry, child: Text(t.retry)),
            ],
          ),
        ],
      ),
    );
  }
}
