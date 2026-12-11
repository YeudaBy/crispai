import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/editor/draft_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';
import 'fake_remote.dart';

Finder field(String label) => find.widgetWithText(TextField, label);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LocalDatabase db;
  late FakeRecipeRemote remote;
  late ProviderContainer container;

  Future<void> pumpDrafts(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = LocalDatabase(NativeDatabase.memory());
    remote = FakeRecipeRemote();
    container = ProviderContainer(
      overrides: fakeOverrides(
        FakeRecipeRepository(),
        viewer: sampleViewer,
        db: db,
        remote: remote,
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
    // Let the sync queue's debounce fire, then unmount. The in-memory database is dropped with
    // the container (closing it waits on work the fake test clock never runs).
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    // Drift closes cancelled stream queries on a zero-delay timer.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('a new recipe is saved on the device, synced and published', (tester) async {
    await pumpDrafts(tester);
    expect(find.textContaining('אין טיוטות'), findsOneWidget);

    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    remote.offline = true;
    await tester.enterText(field('שם המתכון'), 'שקשוקה');
    await tester.enterText(field('מצרכים'), '2 כפות שמן זית\n6 ביצים');
    await tester.enterText(field('אופן ההכנה'), 'מבשלים 10 דקות.');
    await tester.pump(const Duration(milliseconds: 500)); // editor pause → device
    await tester.pump(const Duration(seconds: 2)); // sync debounce → offline
    await tester.pump();

    final drafts = await container.read(draftStoreProvider).list(sampleViewer.id);
    expect(drafts.single.form.title, 'שקשוקה');
    expect(find.text('נשמר במכשיר, ממתין לשליחה'), findsOneWidget);
    expect(remote.calls, isEmpty);

    remote.offline = false;
    await tester.tap(find.text('פרסום'));
    await tester.pumpAndSettle();
    expect(remote.calls, ['create', 'publish r1@1']);
    // The published recipe replaces the editor.
    expect(find.text('מתחילים להכין'), findsOneWidget);
    expect(await container.read(draftStoreProvider).list(sampleViewer.id), isEmpty);
    await finish(tester);
  });

  testWidgets('recipe fields follow the recipe language, not the UI', (tester) async {
    await pumpDrafts(tester);
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field('שם המתכון')).textDirection, TextDirection.rtl);
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(tester.widget<TextField>(field('שם המתכון')).textDirection, TextDirection.ltr);
    // Numbers are not recipe text: they keep the UI direction.
    expect(tester.widget<TextField>(field('כמות')).textDirection, isNull);
    await finish(tester);
  });

  testWidgets('deleting asks first and removes the draft', (tester) async {
    await pumpDrafts(tester);
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('מחיקת הטיוטה'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();
    expect(find.textContaining('אין טיוטות'), findsOneWidget);
    await finish(tester);
  });
}
