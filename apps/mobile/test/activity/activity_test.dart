import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/activity/activity_repository.dart';
import 'package:crispai/features/activity/activity_screen.dart';
import 'package:crispai/features/activity/chat.dart';
import 'package:crispai/features/activity/chat_group.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/recipes/recipe_screen.dart';
import 'package:crispai/features/social/reaction_model.dart';
import 'package:crispai/l10n/generated/app_localizations_he.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const _yeuda = Author(id: 'u7', handle: 'yeuda', displayName: 'יהודה בורודיאנסקי');
const _sarah = Author(id: 'u8', handle: 'sarah', displayName: 'שרה');

final _cake = ActivityRecipe(id: 'r9', title: 'עוגת שמרים', language: 'he', author: _yeuda);

ActivityItem _item(String id, ActivityKind kind, {Author? actor, String? text}) =>
    ActivityItem(id: id, kind: kind, actor: actor, recipe: _cake, text: text, createdAt: _at);

final _at = DateTime.now().subtract(const Duration(hours: 2));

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

    // The home page's preview reads everyone; the chat opens on the people you follow.
    expect(activity.asked.last, ActivityScope.following);
    expect(find.text('שרה'), findsOneWidget);
    // A quiet doodle wallpaper sits behind the messages.
    expect(find.byType(ChatWallpaper), findsOneWidget);
    // The recipe leads as a quote, so the message is just their words.
    expect(find.text('עוגת שמרים'), findsOneWidget);
    expect(find.text('יצא אוורירי'), findsOneWidget);
    expect(find.text('הכנתי את זה עכשיו'), findsNothing);
    expect(find.text('מהמתכון של יהודה בורודיאנסקי'), findsOneWidget);
    // Like a chat: a day divider, and the time on the bubble.
    expect(find.text('היום').evaluate().length + find.text('אתמול').evaluate().length, 1);
    expect(find.text(DateFormat.Hm('he').format(_at)), findsOneWidget);

    // The top bar is the group's: its name and whose messages are in view. It opens the details.
    expect(find.text("What's cooking?"), findsOneWidget);
    await tester.tap(find.text('מהאנשים שבמעקב · לחצו לפרטים'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupInfoScreen), findsOneWidget);
    expect(find.text('מה רואים כאן'), findsOneWidget);
    expect(find.text('איך מופיעים בשיחה'), findsOneWidget);
    expect(find.text('מפרסמים מתכון חדש.'), findsOneWidget);
    expect(find.text('כותבים תגובה על מתכון.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('שינוי בהגדרות'), 200);
    expect(find.text('כרגע: רק מי שעוקב אחריי'), findsOneWidget);

    // Picking everyone goes back to the chat with it.
    await tester.tap(find.text('כל קריספי'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupInfoScreen), findsNothing);
    expect(find.text('מכל קריספי · לחצו לפרטים'), findsOneWidget);
    expect(activity.asked.last, ActivityScope.everyone);
    expect(find.text('מישהו'), findsOneWidget);
    expect(find.text('שרה'), findsNothing);
    // Made it, with nothing to say.
    expect(find.text('הכנתי את זה עכשיו'), findsOneWidget);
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

    await tester.tap(find.text('פרסמתי מתכון חדש'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeScreen), findsOneWidget);
  });

  testWidgets('a cooked post in the feed takes an emoji reaction', (tester) async {
    final social = FakeSocialRepository();
    final activity = FakeActivityRepository(
      items: {
        ActivityScope.following: [
          ActivityItem(
            id: 'cooked:1',
            kind: ActivityKind.cooked,
            actor: _sarah,
            recipe: _cake,
            createdAt: _at,
            targetId: 'p1',
            reactions: const Reactions(counts: [(emoji: Reaction.fire, count: 2)]),
          ),
        ],
      },
    );
    final container = ProviderContainer(
      overrides: fakeOverrides(
        FakeRecipeRepository(),
        viewer: sampleViewer,
        activity: activity,
        social: social,
      ),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/activity');
    await tester.pumpAndSettle();

    // The add button sits beside the bubble, not inside it, so it never makes the bubble taller.
    final add = find.byTooltip('להגיב באימוג׳י');
    final bubble = find.ancestor(of: find.text('עוגת שמרים'), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: bubble, matching: add), findsNothing);
    expect(tester.getRect(add).overlaps(tester.getRect(bubble)), isFalse);

    await tester.tap(find.bySemanticsLabel('אש: 2'));
    await tester.pumpAndSettle();
    expect(social.reactions.single, (ReactionTarget.cookedPost, 'p1', Reaction.fire));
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

    expect(activity.asked.last, ActivityScope.everyone);
    expect(find.text('כמה שמרים?'), findsOneWidget);
    expect(find.textContaining('הגבתי על', findRichText: true), findsNothing);

    // The details offer to sign in instead of the choice of whose messages to see.
    await tester.tap(find.text('מכל קריספי · לחצו לפרטים'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('התחברו כדי לראות'), 200);
    expect(find.textContaining('התחברו כדי לראות'), findsOneWidget);
    expect(find.text('האנשים שבמעקב'), findsNothing);
    expect(find.textContaining('כרגע:'), findsNothing);
  });

  testWidgets('an empty following tab says how to fill it', (tester) async {
    await _pump(tester, FakeActivityRepository(), viewer: sampleViewer);
    expect(find.text('עוד שקט אצל מי שאתם עוקבים אחריו'), findsOneWidget);
  });

  testWidgets('the profile tab has a way into the feed', (tester) async {
    await _pump(tester, FakeActivityRepository(), viewer: sampleViewer, at: '/profile');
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

  testWidgets('home shows the end of the chat and opens all of it on everyone', (tester) async {
    final activity = FakeActivityRepository(
      items: {
        ActivityScope.everyone: [
          for (var i = 0; i < 6; i++)
            _item('cooked:$i', ActivityKind.cooked, actor: _sarah, text: 'הודעה $i'),
        ],
      },
    );
    await _pump(tester, activity, viewer: sampleViewer, at: '/');
    final open = find.text('לכל השיחה');
    final home = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(open, 300, scrollable: home);
    // Four messages from one person: one name over the run.
    expect(find.text('הודעה 3'), findsOneWidget);
    expect(find.text('הודעה 4'), findsNothing);
    expect(find.text('שרה'), findsOneWidget);
    // Bring it to the middle of the screen, clear of the floating navigation bar.
    await Scrollable.ensureVisible(tester.element(open), alignment: 0.5);
    await tester.pumpAndSettle();

    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(ActivityScreen), findsOneWidget);
    expect(activity.asked.last, ActivityScope.everyone);
  });

  testWidgets("the viewer's own message has no name over it", (tester) async {
    final me = Author(id: sampleViewer.id, handle: sampleViewer.handle, displayName: 'אני');
    final activity = FakeActivityRepository(
      items: {
        ActivityScope.following: [_item('cooked:1', ActivityKind.cooked, actor: me)],
      },
    );
    await _pump(tester, activity, viewer: sampleViewer);
    expect(find.text('הכנתי את זה עכשיו'), findsOneWidget);
    expect(find.text('אני'), findsNothing);
  });

  test('chat days read the way people say them', () {
    final t = AppLocalizationsHe();
    final now = DateTime(2026, 12, 14, 9);
    expect(chatDayLabel(t, now, DateTime(2026, 12, 14)), 'היום');
    expect(chatDayLabel(t, now, DateTime(2026, 12, 13)), 'אתמול');
    expect(
      chatDayLabel(t, now, DateTime(2026, 12, 1)),
      DateFormat.MMMMd('he').format(DateTime(2026, 12, 1)),
    );
  });

  test('a run of posts from one person groups under one name, anonymous ones never', () {
    final at = DateTime(2026, 12, 14, 10);
    ActivityItem post(String id, Author? actor, int minutes) => ActivityItem(
      id: id,
      kind: ActivityKind.cooked,
      actor: actor,
      recipe: _cake,
      createdAt: at.add(Duration(minutes: minutes)),
    );
    final rows = chatRows([
      post('4', null, 4),
      post('3', null, 3),
      post('2', _sarah, 2),
      post('1', _sarah, 1),
    ], _sarah.id);
    expect(rows.first, isA<ChatDay>());
    final messages = rows.whereType<ChatMessage>().toList();
    expect(messages.map((m) => m.item.id), ['1', '2', '3', '4']);
    expect(messages.map((m) => (m.first, m.last, m.own)), [
      (true, false, true),
      (false, true, true),
      (true, true, false),
      (true, true, false),
    ]);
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
