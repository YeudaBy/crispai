import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/editor/draft_store.dart';
import 'package:crispai/features/editor/my_recipes.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';
import 'fake_remote.dart';

MyRecipe _mine(String id, String title, MyRecipeStatus status, {String visibility = 'public'}) =>
    MyRecipe(
      id: id,
      title: title,
      status: status,
      updatedAt: DateTime(2026, 12, 3),
      visibility: visibility,
    );

void main() {
  late ProviderContainer container;
  late FakeRecipeRemote remote;

  Future<void> pump(WidgetTester tester, FakeMyRecipesRepository mine) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    remote = FakeRecipeRemote();
    container = ProviderContainer(
      overrides: fakeOverrides(
        FakeRecipeRepository(),
        viewer: sampleViewer,
        db: LocalDatabase(NativeDatabase.memory()),
        remote: remote,
        mine: mine,
      ),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).push('/drafts');
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('lists drafts started on the website next to published recipes', (tester) async {
    final mine = FakeMyRecipesRepository(
      items: [
        _mine('w1', 'עוגת גזר', MyRecipeStatus.draft),
        _mine('p1', 'שקשוקה', MyRecipeStatus.published),
        _mine('p2', 'מרק עדשים', MyRecipeStatus.published, visibility: 'private'),
        _mine('a1', 'פסטה', MyRecipeStatus.archived),
      ],
    );
    await pump(tester, mine);

    expect(find.text('המתכונים שלי'), findsWidgets);
    expect(find.text('עוגת גזר'), findsOneWidget);
    expect(find.text('שקשוקה'), findsOneWidget);
    expect(find.textContaining('טיוטה ·'), findsOneWidget);
    expect(find.textContaining('פרטי ·'), findsOneWidget);
    expect(mine.asked.last, isNull);

    await tester.tap(find.text('טיוטות'));
    await tester.pumpAndSettle();
    expect(mine.asked.last, MyRecipeStatus.draft);
    expect(find.text('עוגת גזר'), findsOneWidget);
    expect(find.text('שקשוקה'), findsNothing);

    await tester.ensureVisible(find.text('בארכיון'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('בארכיון'));
    await tester.pumpAndSettle();
    expect(find.text('פסטה'), findsOneWidget);
    expect(find.text('עוגת גזר'), findsNothing);
    await finish(tester);
  });

  testWidgets('a draft only on this phone comes first, with its sync state', (tester) async {
    final mine = FakeMyRecipesRepository(items: [_mine('p1', 'שקשוקה', MyRecipeStatus.published)]);
    await pump(tester, mine);
    await container
        .read(draftStoreProvider)
        .create(
          ownerId: sampleViewer.id,
          form: const DraftForm(title: 'לחם מחמצת'),
        );
    await tester.pumpAndSettle();

    final local = tester.getTopLeft(find.text('לחם מחמצת')).dy;
    final server = tester.getTopLeft(find.text('שקשוקה')).dy;
    expect(local, lessThan(server));

    // Published recipes are not drafts, so the phone draft stays on the drafts filter only.
    await tester.tap(find.text('פורסמו'));
    await tester.pumpAndSettle();
    expect(find.text('לחם מחמצת'), findsNothing);
    await finish(tester);
  });

  testWidgets('offline, the drafts on this phone are still there', (tester) async {
    final mine = FakeMyRecipesRepository(offline: true);
    await pump(tester, mine);
    await container
        .read(draftStoreProvider)
        .create(
          ownerId: sampleViewer.id,
          form: const DraftForm(title: 'לחם מחמצת'),
        );
    await tester.pumpAndSettle();

    expect(find.text('לחם מחמצת'), findsOneWidget);
    expect(find.text('נסו שוב'), findsOneWidget);

    mine.offline = false;
    mine.items.add(_mine('w1', 'עוגת גזר', MyRecipeStatus.draft));
    await tester.tap(find.text('נסו שוב'));
    await tester.pumpAndSettle();
    expect(find.text('עוגת גזר'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a website draft opens in the editor', (tester) async {
    final mine = FakeMyRecipesRepository();
    await pump(tester, mine);
    final server = await remote.create({
      'title': 'עוגת גזר',
      'ingredient_sections': <Object?>[],
      'step_sections': <Object?>[],
    });
    mine.items.add(_mine(server.id, 'עוגת גזר', MyRecipeStatus.draft));
    await tester.tap(find.text('טיוטות'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('עוגת גזר'));
    await tester.pumpAndSettle();
    expect(remote.calls, contains('fetch ${server.id}'));
    expect(find.widgetWithText(TextField, 'שם המתכון'), findsOneWidget);
    final drafts = await container.read(draftStoreProvider).list(sampleViewer.id);
    expect(drafts.single.serverId, server.id);
    await finish(tester);
  });
}
