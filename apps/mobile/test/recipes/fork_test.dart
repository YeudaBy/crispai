import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/editor/draft_store.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../editor/fake_remote.dart';
import '../fakes.dart';

RecipeDetail _withFork({String? from, int forks = 0}) =>
    RecipeDetail.fromJson({...sampleRecipe.toJson(), 'forked_from_id': from, 'forks': forks});

void main() {
  late ProviderContainer container;
  late FakeRecipeRemote remote;

  Future<void> pump(WidgetTester tester, FakeRecipeRepository repo, {Viewer? viewer}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    remote = FakeRecipeRemote();
    container = ProviderContainer(
      overrides: fakeOverrides(
        repo,
        viewer: viewer,
        db: LocalDatabase(NativeDatabase.memory()),
        remote: remote,
      ),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/r/r1');
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
  }

  testWidgets('"my version" copies the recipe and opens the copy in the editor', (tester) async {
    final repo = FakeRecipeRepository();
    await pump(tester, repo, viewer: sampleViewer);
    final copy = await remote.create({
      'title': 'שקשוקה שלי',
      'ingredient_sections': <Object?>[],
      'step_sections': <Object?>[],
    });
    repo.forkId = copy.id;

    await openMenu(tester);
    expect(find.text('יוצר טיוטה פרטית שלך מהמתכון הזה'), findsOneWidget);
    await tester.tap(find.text('גרסה משלי'));
    await tester.pumpAndSettle();

    expect(repo.forked, ['r1']);
    expect(find.widgetWithText(TextField, 'שם המתכון'), findsOneWidget);
    final drafts = await container.read(draftStoreProvider).list(sampleViewer.id);
    expect(drafts.single.serverId, copy.id);
    await finish(tester);
  });

  testWidgets('signed out, "my version" asks to sign in first', (tester) async {
    final repo = FakeRecipeRepository();
    await pump(tester, repo);
    await openMenu(tester);
    await tester.tap(find.text('גרסה משלי'));
    await tester.pumpAndSettle();
    expect(repo.forked, isEmpty);
    expect(find.text('צריך להתחבר כדי לעשות את זה'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a version names its original and links to it', (tester) async {
    final repo = FakeRecipeRepository()
      ..detail = _withFork(from: 'orig', forks: 2)
      ..others['orig'] = RecipeDetail.fromJson({
        ...sampleRecipe.toJson(),
        'id': 'orig',
        'title': 'שקשוקה של סבתא',
      });
    await pump(tester, repo, viewer: sampleViewer);

    final line = 'גרסה של שקשוקה של סבתא מאת ${sampleRecipe.author.displayName}';
    expect(find.text(line), findsOneWidget);
    expect(find.text('2 גרסאות'), findsOneWidget);

    await tester.tap(find.text(line));
    await tester.pumpAndSettle();
    expect(find.text('שקשוקה של סבתא'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('when the original is gone, the version says so', (tester) async {
    final repo = FakeRecipeRepository()
      ..detail = _withFork(from: 'orig')
      ..gone.add('orig');
    await pump(tester, repo, viewer: sampleViewer);
    expect(find.text('גרסה של מתכון שכבר לא זמין'), findsOneWidget);
    await finish(tester);
  });
}
