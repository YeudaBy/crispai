import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> pumpAt(
  WidgetTester tester,
  String location, {
  FakeSocialRepository? social,
  FakeRecipeRepository? repo,
  Viewer? viewer = sampleViewer,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(
      repo ?? FakeRecipeRepository(),
      viewer: viewer,
      social: social ?? FakeSocialRepository(),
    ),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push(location);
  await tester.pumpAndSettle();
  return container;
}

/// Scrolls the recipe page down to its rating card.
Future<void> _toRating(WidgetTester tester) => tester.scrollUntilVisible(
  find.text('הכנתם? איך יצא?'),
  300,
  scrollable: find
      .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
      .first,
);

void main() {
  testWidgets('rating a recipe updates the stars and the summary', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1', social: social);
    await _toRating(tester);
    expect(find.text('עוד אין דירוגים'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('4 כוכבים'));
    await tester.pumpAndSettle();
    expect(social.rated, 4);
    expect(find.text('4.0 מתוך 5 (1 דירוגים)'), findsOneWidget);
    // Tapping your own rating again clears it.
    await tester.tap(find.bySemanticsLabel('4 כוכבים, הסרת הדירוג שלי'));
    await tester.pumpAndSettle();
    expect(social.rated, isNull);
  });

  testWidgets('the rating by the author jumps to the stars at the end', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1', social: social);
    // No ratings yet: no chip by the author.
    expect(find.bySemanticsLabel(RegExp(r'מתוך 5')), findsNothing);
    await _toRating(tester);
    await tester.tap(find.bySemanticsLabel('4 כוכבים'));
    await tester.pumpAndSettle();
    final scrollable = find
        .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
        .first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    final chip = find.bySemanticsLabel('4.0 מתוך 5 (1 דירוגים)');
    expect(chip, findsOneWidget);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(scrollable).position.pixels, greaterThan(0));
    expect(find.text('הכנתם? איך יצא?').hitTestable(), findsOneWidget);
  });

  testWidgets('signed-out visitors see ratings but cannot rate', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1', social: social, viewer: null);
    await _toRating(tester);
    await tester.tap(find.bySemanticsLabel('4 כוכבים'));
    await tester.pumpAndSettle();
    expect(social.rated, isNull);
    await tester.scrollUntilVisible(
      find.byTooltip('עוד פעולות'),
      -300,
      scrollable: find
          .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    expect(find.text('העתקת קישור'), findsOneWidget);
    expect(find.text('הוספה לאוסף'), findsNothing);
  });

  testWidgets('comments show replies and badges; replying sends the parent id', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);
    expect(find.text('יצא מעולה!'), findsOneWidget);
    expect(find.text('תודה!'), findsOneWidget);
    expect(find.text('כותב/ת המתכון'), findsOneWidget);

    await tester.tap(find.text('תשובה'));
    await tester.pumpAndSettle();
    expect(find.text('תשובה לדנה'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'גם אצלי');
    await tester.pump();
    await tester.tap(find.text('שליחה'));
    await tester.pumpAndSettle();
    expect(social.sentComments.single, ('גם אצלי', 'c1'));

    await tester.enterText(find.byType(TextField), 'Great recipe');
    await tester.pump();
    await tester.tap(find.text('שליחה'));
    await tester.pumpAndSettle();
    expect(social.sentComments.last, ('Great recipe', null));
    // User text keeps its own direction inside the Hebrew UI.
    expect(tester.widget<Text>(find.text('Great recipe')).textDirection, TextDirection.ltr);
  });

  testWidgets('deleting your own comment asks first', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);
    await tester.enterText(find.byType(TextField), 'למחוק');
    await tester.pump();
    await tester.tap(find.text('שליחה'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('מחיקת התגובה'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();
    expect(find.text('למחוק'), findsNothing);
  });

  testWidgets('editing your own comment saves it in place and marks it edited', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);
    await tester.enterText(find.byType(TextField), 'יצא טעים');
    await tester.pump();
    await tester.tap(find.text('שליחה'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('עריכה'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'עריכת התגובה'), 'יצא טעים מאוד');
    await tester.pump();
    await tester.tap(find.text('שמירה'));
    await tester.pumpAndSettle();

    expect(find.text('יצא טעים מאוד'), findsOneWidget);
    expect(find.text('נערך'), findsOneWidget);
    expect(social.comments_.last.body, 'יצא טעים מאוד');
  });

  testWidgets("the recipe's author pins a comment to the top", (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);
    // Only top-level comments can be pinned; the reply has no pin button.
    expect(find.text('הצמדה'), findsOneWidget);

    await tester.tap(find.text('הצמדה'));
    await tester.pumpAndSettle();
    expect(social.comments_.first.pinned, isTrue);
    expect(find.text('נעוץ'), findsOneWidget);
    expect(find.text('ביטול הצמדה'), findsOneWidget);
  });

  testWidgets("someone else's recipe has no pin buttons", (tester) async {
    const someoneElse = Viewer(
      id: 'u9',
      handle: 'chef',
      displayName: 'שף',
      emailVerified: true,
      defaultAvatar: 'whisk',
    );
    await pumpAt(tester, '/r/r1/comments', viewer: someoneElse);
    expect(find.text('הצמדה'), findsNothing);
  });

  testWidgets('your own "I cooked this" post can be deleted, after asking', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments?tab=cooked', social: social);
    await tester.enterText(find.byType(TextField), 'יצא שרוף');
    await tester.pump();
    await tester.tap(find.text('הכנתי!'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('מחיקת הפוסט'));
    await tester.pumpAndSettle();
    expect(find.text('למחוק את הפוסט "בישלתי"?'), findsOneWidget);
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();

    expect(social.deletedCooked, hasLength(1));
    expect(find.text('יצא שרוף'), findsNothing);
  });

  testWidgets('"I cooked this" posts a note', (tester) async {
    await pumpAt(tester, '/r/r1/comments?tab=cooked');
    expect(find.textContaining('עוד אף אחד'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'הוספתי פלפל חריף');
    await tester.pump();
    await tester.tap(find.text('הכנתי!'));
    await tester.pumpAndSettle();
    expect(find.text('הוספתי פלפל חריף'), findsOneWidget);
  });

  testWidgets('following someone from their profile', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/u/dana', social: social);
    expect(find.text('אופה בסופי שבוע'), findsOneWidget);
    await tester.tap(find.text('מעקב'));
    await tester.pumpAndSettle();
    expect(social.follows, {'u2'});
    expect(find.text('במעקב'), findsOneWidget);
  });

  testWidgets('no follow button on your own profile', (tester) async {
    await pumpAt(
      tester,
      '/u/dana',
      viewer: const Viewer(id: 'u2', handle: 'dana', displayName: 'דנה', emailVerified: true),
    );
    expect(find.text('מעקב'), findsNothing);
  });

  testWidgets('collections: Saved goes through the offline-aware repository', (tester) async {
    final social = FakeSocialRepository();
    final repo = FakeRecipeRepository();
    await pumpAt(tester, '/r/r1', social: social, repo: repo);
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הוספה לאוסף'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('שמורים').last);
    await tester.pumpAndSettle();
    expect(repo.savedCalls, [('r1', true)]);
    expect(social.inCollection, isEmpty);

    await tester.tap(find.text('ארוחות שישי'));
    await tester.pumpAndSettle();
    expect(social.inCollection, {'k1'});

    await tester.enterText(find.widgetWithText(TextField, 'אוסף חדש'), 'קינוחים');
    await tester.pump();
    await tester.tap(find.text('יצירה'));
    await tester.pumpAndSettle();
    expect(find.text('קינוחים'), findsOneWidget);
    expect(social.inCollection, hasLength(2));
  });
}
