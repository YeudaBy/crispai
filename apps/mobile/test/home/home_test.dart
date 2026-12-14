import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/snapshot_store.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/home/home_screen.dart';
import 'package:crispai/features/recipes/recipe_repository.dart';
import 'package:crispai/features/search/search_filters.dart';
import 'package:crispai/l10n/generated/app_localizations_he.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeRecipeRepository repo, {
  SnapshotStore? snapshots,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  forgetHomeSnapshots();
  final container = ProviderContainer(
    overrides: fakeOverrides(repo, viewer: sampleViewer, snapshots: snapshots),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester.scrollUntilVisible(
  finder,
  200,
  // The page itself; the carousels inside it scroll sideways.
  scrollable: find
      .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
      .first,
);

void main() {
  test('greets by the time of day', () {
    final t = AppLocalizationsHe();
    expect(greetingFor(t, 7), 'בוקר טוב');
    expect(greetingFor(t, 13), 'צהריים טובים');
    expect(greetingFor(t, 19), 'ערב טוב');
    expect(greetingFor(t, 23), 'לילה טוב');
    expect(greetingFor(t, 2), 'לילה טוב');
  });

  test('filters travel in a search link and back', () {
    const filters = SearchFilters(category: 'soup', diets: {'vegan'}, maxMinutes: 30);
    final uri = Uri.parse(filters.link);
    expect(uri.path, '/search');
    expect(SearchFilters.fromQuery(uri.queryParametersAll), filters);
    expect(SearchFilters.fromQuery(const {}), isNull);
    expect(
      SearchFilters.fromQuery(const {
        'difficulty': ['easy'],
        'max_minutes': ['nope'],
      }),
      const SearchFilters(difficulty: Difficulty.easy),
    );
  });

  testWidgets('home has the greeting, rows and a recipe of the week', (tester) async {
    final repo = FakeRecipeRepository();
    await _pump(tester, repo);
    expect(find.text('מה מבשלים או אופים היום?'), findsOneWidget);
    expect(find.textContaining('נועה'), findsWidgets);
    expect(find.text('מהיר לאמצע השבוע'), findsOneWidget);
    // The quick row asks for recipes of half an hour at most.
    expect(repo.lastFilters, const SearchFilters(maxMinutes: 30));
    await _scrollTo(tester, find.text('המתכון של השבוע'));
    await _scrollTo(tester, find.text('חם עכשיו'));
    await _scrollTo(tester, find.text('חדשים'));
    expect(repo.feeds, containsAll([Feed.trending, Feed.newest, Feed.following]));
  });

  testWidgets('a category or a quick filter opens search with that filter', (tester) async {
    final repo = FakeRecipeRepository();
    final container = await _pump(tester, repo);
    await tester.tap(find.bySemanticsLabel('מרקים'));
    await tester.pumpAndSettle();
    expect(repo.lastFilters?.category, 'soup');

    container.read(routerProvider).go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('צמחוני'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('צמחוני'));
    await tester.pumpAndSettle();
    expect(repo.lastFilters, const SearchFilters(diets: {'vegetarian'}));
    // The active filter shows on the search page, ready to remove.
    expect(find.bySemanticsLabel(RegExp('צמחוני|vegetarian')), findsWidgets);
  });

  testWidgets('the top of home is the greeting, then search with the bell beside it', (
    tester,
  ) async {
    final container = await _pump(tester, FakeRecipeRepository());
    // No app-name row and no profile picture: the profile is in the bottom bar.
    expect(find.text('Crispi'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^התראות')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('מתכון, מצרך או שף'));
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).state.uri.path, '/search');
  });

  testWidgets('a carousel card opens its recipe', (tester) async {
    final container = await _pump(tester, FakeRecipeRepository());
    expect(find.byType(CarouselView), findsWidgets);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^מתכון 0,')).first);
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).state.uri.path, '/r/r0');
  });

  testWidgets('the profile tab has settings and the cooking chat', (tester) async {
    final container = await _pump(tester, FakeRecipeRepository());
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    expect(find.byTooltip('הגדרות חשבון'), findsOneWidget);
    await tester.tap(find.byTooltip('מה מבשלים'));
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).state.uri.path, '/activity');
  });

  testWidgets('a row\'s "all" link opens the whole feed', (tester) async {
    final container = await _pump(tester, FakeRecipeRepository());
    await _scrollTo(tester, find.bySemanticsLabel('כל המתכונים: חם עכשיו'));
    await tester.tap(find.bySemanticsLabel('כל המתכונים: חם עכשיו'));
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).state.uri.path, '/feed/trending');
    expect(find.text('מתכון 0'), findsOneWidget);
  });

  testWidgets('a new site with no recipes invites the first one', (tester) async {
    await _pump(tester, FakeRecipeRepository()..empty = true);
    expect(find.text('עוד אין כאן מתכונים'), findsOneWidget);
    expect(find.text('מתכון חדש'), findsOneWidget);
    expect(find.text('המתכון של השבוע'), findsNothing);
  });

  testWidgets('home opens on the rows saved last time while fresh ones load', (tester) async {
    final snapshots = MemorySnapshotStore();
    // A first run saves the rows it loaded.
    await _pump(tester, FakeRecipeRepository(), snapshots: snapshots);
    final saved = snapshots.values['home-trending-u1']! as List;
    expect(saved, hasLength(3));
    expect(RecipeCardData.fromJson((saved.first as Map).cast()).title, 'מתכון 0');

    // The next run shows them before the network answers.
    snapshots.values['home-trending-u1'] = [
      {...(saved.first as Map).cast<String, Object?>(), 'title': 'מהפעם הקודמת'},
    ];
    final slow = _SlowRepository();
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, slow, snapshots: snapshots);
    expect(find.text('מהפעם הקודמת'), findsWidgets);
    expect(slow.feeds, contains(Feed.trending));

    slow.answer.complete();
    await tester.pumpAndSettle();
    expect(find.text('מהפעם הקודמת'), findsNothing);
  });
}

/// Feeds that wait until the test lets them answer.
class _SlowRepository extends FakeRecipeRepository {
  final answer = Completer<void>();

  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) async {
    final page = await super.feed(feed, cursor: cursor);
    await answer.future;
    return page;
  }
}
