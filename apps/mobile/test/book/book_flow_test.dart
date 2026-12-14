import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/book/book_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> pumpAt(
  WidgetTester tester,
  String location, {
  Viewer? viewer = sampleViewer,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
  return container;
}

Finder field(String label) =>
    find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == label);

void main() {
  testWidgets('signed out, the book opens empty and a new recipe is written and opened', (
    tester,
  ) async {
    final container = await pumpAt(tester, '/saved', viewer: null);
    expect(find.text('עוד אין כאן מתכונים'), findsOneWidget);

    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.enterText(field('שם המתכון'), 'חביתה');
    await tester.enterText(field('מצרכים'), '2 ביצים\nמלח');
    await tester.enterText(field('אופן ההכנה'), 'מטגנים 3 דקות');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('סיום'));
    await tester.pumpAndSettle();

    expect(find.text('חביתה'), findsWidgets);
    expect(find.text('שמור בטלפון, נפתח גם בלי אינטרנט'), findsOneWidget);
    final saved = (await tester.runAsync(
      () => container.read(bookStoreProvider).watchAll().first,
    ))!;
    expect(saved.single.recipe.steps.single.timers.single.seconds, 180);
  });

  testWidgets('a cloud recipe is saved to the book and then opens from it', (tester) async {
    final container = await pumpAt(tester, '/r/r1');
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('שמירה לספר בטלפון'));
    await tester.pumpAndSettle();
    expect(find.text('המתכון נשמר בספר שלך בטלפון'), findsOneWidget);

    final copy = ((await tester.runAsync(
      () => container.read(bookStoreProvider).watchAll().first,
    ))!).single;
    expect(copy.sourceId, 'r1');

    // The toast sits over the floating menu button until it goes.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('פתיחה מהספר בטלפון'));
    await tester.pumpAndSettle();
    expect(find.text('העתק שלך מהמתכון של נועה כהן'), findsNothing);
    expect(find.text('העותק שלך מהמתכון של נועה כהן'), findsOneWidget);
  });
}
