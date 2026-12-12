import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/activity/activity_repository.dart';
import 'package:crispai/features/activity/activity_screen.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/recipes/recipe_screen.dart';
import 'package:crispai/l10n/generated/app_localizations_he.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const _yeuda = Author(id: 'u7', handle: 'yeuda', displayName: 'יהודה בורודיאנסקי');
const _sarah = Author(id: 'u8', handle: 'sarah', displayName: 'שרה');

final _cake = ActivityRecipe(id: 'r9', title: 'עוגת שמרים', language: 'he', author: _yeuda);

ActivityItem _item(String id, ActivityKind kind, {Author? actor, String? text}) => ActivityItem(
  id: id,
  kind: kind,
  actor: actor,
  recipe: _cake,
  text: text,
  createdAt: DateTime.now().subtract(const Duration(hours: 2)),
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeActivityRepository activity, {
  Viewer? viewer,
  String at = '/activity',
}) async {
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer, activity: activity),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).go(at);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('signed in, it opens on the people you follow and names them', (tester) async {
    final activity = FakeActivityRepository(
      items: {
        ActivityScope.following: [
          _item('cooked:1', ActivityKind.cooked, actor: _sarah, text: 'יצא אוורירי'),
        ],
        ActivityScope.everyone: [_item('cooked:2', ActivityKind.cooked)],
      },
    );
    await _pump(tester, activity, viewer: sampleViewer);

    expect(activity.asked, [ActivityScope.following]);
    expect(find.text('שרה'), findsOneWidget);
    expect(find.textContaining('הכנתי את', findRichText: true), findsOneWidget);
    expect(find.textContaining('עוגת שמרים', findRichText: true), findsOneWidget);
    expect(find.text('יצא אוורירי'), findsOneWidget);
    expect(find.text('מהמתכון של יהודה בורודיאנסקי'), findsOneWidget);
    expect(find.text('לפני שעתיים'), findsOneWidget);

    await tester.tap(find.text('כולם'));
    await tester.pumpAndSettle();
    expect(activity.asked.last, ActivityScope.everyone);
    expect(find.text('מישהו'), findsOneWidget);
    expect(find.text('שרה'), findsNothing);
  });

  testWidgets('tapping a post opens its recipe', (tester) async {
    final activity = FakeActivityRepository(
      items: {
        ActivityScope.following: [_item('published:1', ActivityKind.published, actor: _yeuda)],
      },
    );
    await _pump(tester, activity, viewer: sampleViewer);
    // The author's own recipe: no "from" line.
    expect(find.textContaining('מהמתכון של'), findsNothing);

    await tester.tap(find.textContaining('פרסמתי מתכון חדש:', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeScreen), findsOneWidget);
  });

  testWidgets('signed out, it shows everyone and offers to sign in', (tester) async {
    final activity = FakeActivityRepository(
      items: {
        ActivityScope.everyone: [
          _item('commented:1', ActivityKind.commented, actor: _sarah, text: 'כמה שמרים?'),
        ],
      },
    );
    await _pump(tester, activity);

    expect(activity.asked, [ActivityScope.everyone]);
    expect(find.text('במעקב'), findsNothing);
    expect(find.textContaining('התחברו כדי לראות'), findsOneWidget);
    expect(find.textContaining('הגבתי על', findRichText: true), findsOneWidget);
  });

  testWidgets('an empty following tab says how to fill it', (tester) async {
    await _pump(tester, FakeActivityRepository(), viewer: sampleViewer);
    expect(find.text('עוד שקט אצל מי שאתם עוקבים אחריו'), findsOneWidget);
  });

  testWidgets('home has a way into the feed', (tester) async {
    await _pump(tester, FakeActivityRepository(), viewer: sampleViewer, at: '/');
    await tester.tap(find.byTooltip('מה מבשלים'));
    await tester.pumpAndSettle();
    expect(find.byType(ActivityScreen), findsOneWidget);
  });

  testWidgets('settings saves who sees your activity', (tester) async {
    final activity = FakeActivityRepository();
    final container = await _pump(tester, activity, viewer: sampleViewer, at: '/settings');

    final anonymous = find.text('כולם, בלי שם');
    await tester.scrollUntilVisible(anonymous, 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('רק מי שעוקב אחריי'), findsOneWidget);
    await tester.tap(anonymous);
    await tester.pumpAndSettle();

    expect(activity.saved, [ActivityVisibility.anonymous]);
    expect(container.read(sessionProvider).value?.activityVisibility, ActivityVisibility.anonymous);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^כולם, בלי שם'))),
      matchesSemantics(
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        hasTapAction: false,
      ),
    );
  });

  testWidgets('a failed save goes back to the saved choice', (tester) async {
    final activity = FakeActivityRepository(failSave: true);
    await _pump(tester, activity, viewer: sampleViewer, at: '/settings');

    final public = find.text('עם השם שלי, גם אצל מי שלא עוקב אחריי.');
    await tester.scrollUntilVisible(public, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(public);
    await tester.pumpAndSettle();
    expect(find.text('משהו השתבש. בדקו את החיבור ונסו שוב.'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^רק מי שעוקב אחריי'))),
      matchesSemantics(
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
      ),
    );
  });

  test('times read the way people say them', () {
    final t = AppLocalizationsHe();
    final now = DateTime(2026, 12, 12, 12);
    expect(activityWhen(t, now, now.subtract(const Duration(seconds: 20))), 'עכשיו');
    expect(activityWhen(t, now, now.subtract(const Duration(minutes: 1))), 'לפני דקה');
    expect(activityWhen(t, now, now.subtract(const Duration(minutes: 5))), 'לפני 5 דקות');
    expect(activityWhen(t, now, now.subtract(const Duration(hours: 2))), 'לפני שעתיים');
    expect(activityWhen(t, now, now.subtract(const Duration(days: 1))), 'אתמול');
    expect(activityWhen(t, now, now.subtract(const Duration(days: 3))), 'לפני 3 ימים');
  });
}
