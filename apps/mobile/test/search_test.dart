import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/search/search_filters.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  test('filters become the same query the web sends', () {
    const f = SearchFilters(
      category: 'soup',
      diets: {'vegan'},
      difficulty: Difficulty.easy,
      maxMinutes: 30,
      sort: SortOrder.newest,
    );
    expect(f.toQuery(' עדשים '), {
      'q': 'עדשים',
      'category': 'soup',
      'diet': ['vegan'],
      'difficulty': 'easy',
      'max_minutes': 30,
      'sort': 'new',
    });
    // The order has its own pill, so it isn't counted as a filter.
    expect(f.activeCount, 4);
    expect(f.link, '/search?category=soup&diet=vegan&difficulty=easy&max_minutes=30&sort=new');
    expect(SearchFilters.fromQuery(Uri.parse(f.link).queryParametersAll), f);
    expect(const SearchFilters(sort: SortOrder.quick).toQuery(''), {'sort': 'quick'});
    expect(SortOrder.parse('rating'), SortOrder.rating);
    expect(SortOrder.parse('nope'), SortOrder.popular);
    expect(const SearchFilters().toQuery(''), {'sort': 'popular'});
    expect(f.copyWith(category: () => null).category, isNull);
  });

  test('a cuisine filter is sent, read back and linked like the web', () {
    const f = SearchFilters(cuisine: 'italian');
    expect(f.toQuery(''), {'cuisine': 'italian', 'sort': 'popular'});
    expect(f.activeCount, 1);
    expect(
      SearchFilters.fromQuery(const {
        'cuisine': ['italian'],
      }),
      f,
    );
    expect(f.link, '/search?cuisine=italian');
    expect(f.copyWith(cuisine: () => null), const SearchFilters());
  });

  test('splits the ingredients you have', () {
    expect(splitIngredients('עגבניות, פסטה ואורז'), ['עגבניות', 'פסטה', 'אורז']);
    expect(splitIngredients(' , '), isEmpty);
  });

  testWidgets('the filter sheet applies filters and shows them as chips', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeRecipeRepository();
    final container = ProviderContainer(overrides: fakeOverrides(repo));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/search');
    await tester.pumpAndSettle();

    // Screen readers can press the filter button too, not only fingers.
    final semantics = tester.ensureSemantics();
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('סינון'))
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    semantics.dispose();
    await tester.tap(find.bySemanticsLabel('סינון'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מרקים'));
    await tester.tap(find.text('טבעוני'));
    await tester.pump();
    await tester.tap(find.text('הצגת תוצאות'));
    await tester.pumpAndSettle();

    expect(repo.lastFilters?.category, 'soup');
    expect(repo.lastFilters?.diets, {'vegan'});
    expect(find.text('מרקים'), findsOneWidget);
    expect(find.bySemanticsLabel('סינון (2)'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('הסרת מרקים'));
    await tester.pumpAndSettle();
    expect(repo.lastFilters?.category, isNull);
  });

  testWidgets('a website search link opens with its words and filters', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeRecipeRepository();
    final container = ProviderContainer(overrides: fakeOverrides(repo));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container
        .read(routerProvider)
        .go('https://app.crispai.yeudaby.com/search?q=%D7%A2%D7%93%D7%A9%D7%99%D7%9D&diet=vegan');
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'עדשים'), findsOneWidget);
    expect(repo.lastQuery, 'עדשים');
    expect(repo.lastFilters?.diets, {'vegan'});
  });

  testWidgets('"what I have" mode lists matching recipes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/search');
    await tester.pumpAndSettle();

    await tester.tap(find.text('מה יש לי'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'עגבניות, פסטה');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining('משתמש ב: עגבניות'), findsOneWidget);
    expect(find.textContaining('חסרים 2 מצרכים'), findsOneWidget);
  });

  testWidgets('difficulty is a slider from "any" to hard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeRecipeRepository();
    final container = ProviderContainer(overrides: fakeOverrides(repo));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/search');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('סינון'));
    await tester.pumpAndSettle();

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.value, 0);
    expect(slider.semanticFormatterCallback!(0), 'הכול');
    slider.onChanged!(2);
    await tester.pump();
    await tester.tap(find.text('הצגת תוצאות'));
    await tester.pumpAndSettle();
    expect(repo.lastFilters?.difficulty, Difficulty.medium);
  });
}
