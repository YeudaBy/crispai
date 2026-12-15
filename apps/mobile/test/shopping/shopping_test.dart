import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/shopping/shopping_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

ShoppingItem _item(String id, String text, {bool checked = false, String? recipeId}) =>
    ShoppingItem(
      id: id,
      text: text,
      checked: checked,
      createdAt: DateTime(2026, 12, 3),
      recipeId: recipeId,
      recipeTitle: recipeId == null ? null : 'שקשוקה',
    );

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeShoppingRepository shopping, {
  Viewer? viewer = sampleViewer,
  String at = '/shopping',
  bool push = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer, shopping: shopping),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  final router = container.read(routerProvider);
  push ? router.push(at) : router.go(at);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('lists what is still to buy first, and adds a typed line', (tester) async {
    final shopping = FakeShoppingRepository(
      items: [_item('a', 'חלב', checked: true), _item('b', 'לחם')],
    );
    await _pump(tester, shopping);

    final bread = tester.getTopLeft(find.text('לחם')).dy;
    final milk = tester.getTopLeft(find.text('חלב')).dy;
    expect(bread, lessThan(milk));

    await tester.enterText(find.byType(TextField), '  עגבניות ');
    await tester.tap(find.text('הוספה'));
    await tester.pumpAndSettle();
    expect(shopping.added.single.$1, ['עגבניות']);
    expect(find.text('עגבניות'), findsOneWidget);
  });

  testWidgets('ticking, removing and clearing what was bought', (tester) async {
    final shopping = FakeShoppingRepository(items: [_item('a', 'חלב'), _item('b', 'לחם')]);
    await _pump(tester, shopping);

    expect(find.text('הסרת מה שנקנה'), findsNothing);
    await tester.tap(find.text('חלב'));
    await tester.pumpAndSettle();
    expect(shopping.items.first.checked, isTrue);

    await tester.tap(find.text('הסרת מה שנקנה'));
    await tester.pumpAndSettle();
    expect(shopping.cleared, [true]);
    expect(find.text('חלב'), findsNothing);

    await tester.tap(find.byTooltip('הסרה: לחם'));
    await tester.pumpAndSettle();
    expect(shopping.items, isEmpty);
    expect(find.text('הסל עוד ריק'), findsOneWidget);
  });

  testWidgets('clearing everything asks first', (tester) async {
    final shopping = FakeShoppingRepository(items: [_item('a', 'חלב')]);
    await _pump(tester, shopping);

    await tester.tap(find.text('ניקוי הרשימה'));
    await tester.pumpAndSettle();
    expect(find.text('לנקות את כל רשימת הקניות?'), findsOneWidget);
    await tester.tap(find.text('ביטול'));
    await tester.pumpAndSettle();
    expect(shopping.cleared, isEmpty);

    await tester.tap(find.text('ניקוי הרשימה'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();
    expect(shopping.cleared, [false]);
    expect(find.text('הסל עוד ריק'), findsOneWidget);
  });

  testWidgets('a line from a recipe says which recipe and opens it', (tester) async {
    final shopping = FakeShoppingRepository(items: [_item('a', '6 ביצים', recipeId: 'r1')]);
    await _pump(tester, shopping);

    await tester.tap(find.text('6 ביצים'));
    await tester.pumpAndSettle();
    expect(find.text('מהמתכון'), findsOneWidget);
    expect(find.text('שקשוקה'), findsOneWidget);
    await tester.tap(find.text('למתכון'));
    await tester.pumpAndSettle();
    expect(find.text('מתחילים להכין'), findsOneWidget);
  });

  testWidgets('signed out, it asks people to sign in', (tester) async {
    await _pump(tester, FakeShoppingRepository(), viewer: null);
    expect(find.text('צריך להתחבר כדי לשמור רשימת קניות'), findsOneWidget);
  });

  group('from a recipe', () {
    testWidgets('the cart beside an ingredient adds that line, with the recipe', (tester) async {
      final shopping = FakeShoppingRepository();
      await _pump(tester, shopping, at: '/r/r1', push: true);

      await tester.ensureVisible(find.byTooltip('הוספת 6 ביצים לרשימת הקניות'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('הוספת 6 ביצים לרשימת הקניות'));
      await tester.pump();
      expect(shopping.added.single.$1, ['6 ביצים']);
      expect(shopping.added.single.$2, 'r1');
      expect(find.text('נוסף לרשימת הקניות'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('"add what is missing" skips ticked ingredients', (tester) async {
      final shopping = FakeShoppingRepository();
      await _pump(tester, shopping, at: '/r/r1', push: true);

      await tester.tap(find.text('2 כפות שמן זית'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('הוספת מה שחסר לרשימה'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('הוספת מה שחסר לרשימה'));
      await tester.pump();
      expect(shopping.added.single.$1, ['6 ביצים']);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Already on the list: nothing new. This time from the cart in the bottom bar.
      await tester.tap(find.bySemanticsLabel('הוספת מה שחסר לרשימה').last);
      await tester.pump();
      expect(find.text('כבר ברשימה'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('signed out, it asks to sign in and adds nothing', (tester) async {
      final shopping = FakeShoppingRepository();
      await _pump(tester, shopping, viewer: null, at: '/r/r1', push: true);

      await tester.ensureVisible(find.byTooltip('הוספת 6 ביצים לרשימת הקניות'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('הוספת 6 ביצים לרשימת הקניות'));
      await tester.pump();
      expect(shopping.added, isEmpty);
      expect(find.text('צריך להתחבר כדי לשמור רשימת קניות'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
