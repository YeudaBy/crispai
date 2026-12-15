import 'package:crispai/app/app.dart';
import 'package:crispai/app/app_links.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/collections/collections_screen.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeCollectionsRepository collections,
  String route,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(
      FakeRecipeRepository(),
      viewer: sampleViewer,
      collections: collections,
    ),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  container.read(routerProvider).go(route);
  await tester.pumpAndSettle();
  return container;
}

const _card = RecipeCardData(
  id: 'r9',
  title: 'חלה מתוקה',
  author: Author(id: 'u2', handle: 'baker', displayName: 'אופה'),
);

void main() {
  testWidgets('the saved tab lists collections, apart from "Saved"', (tester) async {
    final repo = FakeCollectionsRepository(
      collections: [
        sampleCollection(id: 'saved', name: 'Saved', isDefault: true, itemCount: 4),
        sampleCollection(itemCount: 3),
        sampleCollection(id: 'c2', name: 'אפייה', isPublic: true),
      ],
    );
    await _pump(tester, repo, '/saved?view=collections');

    expect(find.byType(CollectionCard), findsNWidgets(2));
    expect(find.text('ארוחות שישי'), findsOneWidget);
    expect(find.text('3 מתכונים · פרטי'), findsOneWidget);
    expect(find.text('ריק · ציבורי'), findsOneWidget);
  });

  testWidgets('a new collection opens once it is made', (tester) async {
    final repo = FakeCollectionsRepository();
    await _pump(tester, repo, '/saved?view=collections');
    expect(find.text('אין לך אוספים עדיין'), findsOneWidget);

    await tester.tap(find.text('אוסף חדש'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  מרקים  ');
    await tester.pump();
    await tester.tap(find.text('יצירה'));
    await tester.pumpAndSettle();

    expect(repo.collections.single.name, 'מרקים');
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(find.text('האוסף ריק'), findsOneWidget);
  });

  testWidgets('the owner renames, opens and deletes a collection', (tester) async {
    final repo = FakeCollectionsRepository(
      collections: [sampleCollection(itemCount: 1)],
      recipes: {
        'c1': [_card],
      },
    );
    await _pump(tester, repo, '/saved?view=collections');
    await tester.tap(find.byType(CollectionCard));
    await tester.pumpAndSettle();
    expect(find.text('חלה מתוקה'), findsOneWidget);

    await tester.tap(find.byTooltip('פעולות על האוסף'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('שינוי שם'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'שבת');
    await tester.pump();
    await tester.tap(find.text('שמירה'));
    await tester.pumpAndSettle();
    expect(repo.collections.single.name, 'שבת');
    expect(find.widgetWithText(AppBar, 'שבת'), findsOneWidget);

    await tester.tap(find.byTooltip('פעולות על האוסף'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הפיכה לציבורי'));
    await tester.pumpAndSettle();
    expect(repo.collections.single.isPublic, isTrue);
    expect(find.textContaining('ציבורי'), findsOneWidget);

    await tester.tap(find.byTooltip('פעולות על האוסף'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקת האוסף'));
    await tester.pumpAndSettle();
    expect(find.text('למחוק את האוסף? המתכונים עצמם לא יימחקו.'), findsOneWidget);
    await tester.tap(find.text('מחיקת האוסף').last);
    await tester.pumpAndSettle();

    expect(repo.deleted, ['c1']);
    expect(find.byType(CollectionScreen), findsNothing);
    expect(find.text('אין לך אוספים עדיין'), findsOneWidget);
  });

  testWidgets("someone else's collection has no owner menu", (tester) async {
    final repo = FakeCollectionsRepository(
      collections: [sampleCollection(ownerId: 'u2', isPublic: true)],
    );
    await _pump(tester, repo, '/collections/c1');
    expect(find.widgetWithText(AppBar, 'ארוחות שישי'), findsOneWidget);
    expect(find.byTooltip('פעולות על האוסף'), findsNothing);
    expect(find.text('מישהו אחר'), findsOneWidget);
  });

  testWidgets('a missing collection says so', (tester) async {
    await _pump(tester, FakeCollectionsRepository(), '/collections/nope');
    expect(find.text('האוסף הזה לא קיים או שהוא פרטי.'), findsOneWidget);
  });

  test('website collection links open in the app', () {
    const id = '0b6f3c1e-2f4a-4c55-9a3e-1d2b3c4d5e6f';
    expect(
      webLinkLocation(Uri.parse('https://crispai.yeudaby.com/collections/$id')),
      '/collections/$id',
    );
    expect(webLinkLocation(Uri.parse('https://crispai.yeudaby.com/collections/x')), isNull);
  });

  testWidgets('a profile shows their public collections in a tab of its own', (tester) async {
    final repo = FakeCollectionsRepository(
      collections: [
        sampleCollection(id: 'p1', name: 'עוגות', isPublic: true, itemCount: 2, ownerId: 'u2'),
        sampleCollection(id: 'p2', name: 'סודי', ownerId: 'u2'),
        sampleCollection(id: 'p3', name: 'של נועה', isPublic: true),
      ],
    );
    await _pump(tester, repo, '/u/dana');

    expect(find.byType(CollectionCard), findsNothing);
    await tester.tap(find.text('אוספים · 1'));
    await tester.pumpAndSettle();

    expect(find.byType(CollectionCard), findsOneWidget);
    expect(find.text('עוגות'), findsOneWidget);
    expect(find.text('2 מתכונים'), findsOneWidget);
    expect(find.text('סודי'), findsNothing);

    // The grid sits under the profile's photo and header.
    await tester.ensureVisible(find.text('עוגות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('עוגות'));
    await tester.pumpAndSettle();
    expect(find.byType(CollectionScreen), findsOneWidget);
  });

  testWidgets('no collections tab on a profile without public collections', (tester) async {
    final repo = FakeCollectionsRepository(
      collections: [sampleCollection(id: 'p2', name: 'סודי', ownerId: 'u2')],
    );
    await _pump(tester, repo, '/u/dana');
    expect(find.textContaining('אוספים ·'), findsNothing);
  });
}
