import 'package:crispai/app/app.dart';
import 'package:crispai/features/book/book_store.dart';
import 'package:crispai/features/book/share_inbox.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> pumpApp(WidgetTester tester, FakeShareSource shares) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer, shares: shares),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  return container;
}

Finder field(String label) =>
    find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == label);

void main() {
  testWidgets('a recipe shared at launch opens in the editor, already sorted', (tester) async {
    final container = await pumpApp(
      tester,
      FakeShareSource([
        const SharedItem(text: 'חביתה\nמצרכים:\n2 ביצים\nאופן הכנה:\nמטגנים 3 דקות'),
      ]),
    );

    expect(find.text('מתכון חדש'), findsWidgets);
    expect(tester.widget<TextField>(field('שם המתכון')).controller!.text, 'חביתה');
    expect(tester.widget<TextField>(field('מצרכים')).controller!.text, '2 ביצים');
    expect(tester.widget<TextField>(field('אופן ההכנה')).controller!.text, 'מטגנים 3 דקות');

    final saved = (await tester.runAsync(
      () => container.read(bookStoreProvider).watchAll().first,
    ))!;
    expect(saved.single.recipe.title, 'חביתה');
    expect(saved.single.recipe.author.id, sampleViewer.id);
  });

  testWidgets('a recipe shared while the app is open opens too', (tester) async {
    final shares = FakeShareSource();
    final container = await pumpApp(tester, shares);
    shares.send(const SharedItem(subject: 'Pancakes', text: 'https://example.com/pancakes'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(field('שם המתכון')).controller!.text, 'Pancakes');
    final saved = (await tester.runAsync(
      () => container.read(bookStoreProvider).watchAll().first,
    ))!;
    expect(saved.single.recipe.language, 'en');
  });

  test('an empty share is ignored', () {
    expect(SharedItem.fromMap({'subject': ' ', 'text': ''}), isNull);
    expect(SharedItem.fromMap('nope'), isNull);
    expect(SharedItem.fromMap({'text': 'שקשוקה'})?.text, 'שקשוקה');
  });
}
