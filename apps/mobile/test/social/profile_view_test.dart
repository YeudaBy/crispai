import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/activity/activity_repository.dart';
import 'package:crispai/features/activity/activity_screen.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/social/profile_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const _dana = Author(id: 'u2', handle: 'dana', displayName: 'דנה');

ActivityItem _post(String id, String text, {Author actor = _dana, int hoursAgo = 2}) =>
    ActivityItem(
      id: id,
      kind: ActivityKind.commented,
      actor: actor,
      recipe: const ActivityRecipe(id: 'r9', title: 'עוגת שמרים', language: 'he', author: _dana),
      text: text,
      createdAt: DateTime.now().subtract(Duration(hours: hoursAgo)),
    );

RecipeCardData _card(String id, {int likes = 0, String? cover, int cooked = 0, double? rating}) =>
    RecipeCardData(
      id: id,
      title: 'מתכון $id',
      author: _dana,
      coverUrl: cover,
      likes: likes,
      cooked: cooked,
      rating: rating,
      totalMinutes: 30,
    );

Future<ProviderContainer> _pump(
  WidgetTester tester,
  String location, {
  FakeSocialRepository? social,
  FakeActivityRepository? activity,
  FakeRecipeRepository? recipes,
  Viewer? viewer = sampleViewer,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(
      recipes ?? FakeRecipeRepository(),
      viewer: viewer,
      social: social ?? FakeSocialRepository(),
      activity: activity ?? FakeActivityRepository(),
    ),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push(location);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('who may read a profile\'s activity', () {
    test('your own is always open', () {
      for (final v in ActivityVisibility.values) {
        expect(activityAccess(me: true, visibility: v, following: false), ActivityAccess.open);
      }
    });

    test('public is open, followers only locks for strangers, anonymous has no tab', () {
      expect(
        activityAccess(me: false, visibility: ActivityVisibility.public, following: false),
        ActivityAccess.open,
      );
      expect(
        activityAccess(me: false, visibility: ActivityVisibility.followers, following: false),
        ActivityAccess.locked,
      );
      expect(
        activityAccess(me: false, visibility: ActivityVisibility.followers, following: true),
        ActivityAccess.open,
      );
      expect(
        activityAccess(me: false, visibility: ActivityVisibility.anonymous, following: true),
        ActivityAccess.hidden,
      );
    });
  });

  group('the featured recipe', () {
    test('needs four recipes, and the most liked one with a photo and a like', () {
      final three = [_card('a', likes: 9, cover: 'x'), _card('b'), _card('c')];
      expect(pickFeatured(three), isNull);
      final four = [...three, _card('d', likes: 12, cover: 'y')];
      expect(pickFeatured(four)?.id, 'd');
    });

    test('none when the most liked has no photo, or nothing has a like', () {
      expect(pickFeatured([_card('a', likes: 5), _card('b'), _card('c'), _card('d')]), isNull);
      expect(pickFeatured([_card('a', cover: 'x'), _card('b'), _card('c'), _card('d')]), isNull);
    });
  });

  testWidgets('cards show the rating and how many made it', (tester) async {
    final recipes = FakeRecipeRepository()
      ..authored = [_card('a', cooked: 3, rating: 4.5), _card('b', cooked: 1)];
    await _pump(tester, '/u/dana', recipes: recipes);
    expect(find.byType(ProfileRecipeCard), findsNWidgets(2));
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('הכינו 3 פעמים'), findsOneWidget);
    expect(find.text('הכינו פעם אחת'), findsOneWidget);
    expect(find.byType(FeaturedRecipeCard), findsNothing);
  });

  testWidgets('followers only: a stranger sees a locked card, and following opens it', (
    tester,
  ) async {
    final social = FakeSocialRepository();
    final activity = FakeActivityRepository(
      byUser: {
        'u2': [_post('a1', 'יצא מעולה')],
      },
    );
    await _pump(tester, '/u/dana', social: social, activity: activity);

    await tester.tap(find.text('פעילות'));
    await tester.pumpAndSettle();
    expect(find.byType(LockedActivityCard), findsOneWidget);
    expect(find.text('הפעילות של דנה'), findsOneWidget);
    expect(find.text('יצא מעולה'), findsNothing);

    // The card's own follow button.
    final follow = find.descendant(
      of: find.byType(LockedActivityCard),
      matching: find.text('מעקב'),
    );
    await tester.ensureVisible(follow);
    await tester.pumpAndSettle();
    await tester.tap(follow);
    await tester.pumpAndSettle();
    expect(social.follows, contains('u2'));
    expect(find.byType(LockedActivityCard), findsNothing);
    expect(find.text('יצא מעולה'), findsOneWidget);
  });

  testWidgets('public: anyone reads it, newest first and without the name on each bubble', (
    tester,
  ) async {
    final social = FakeSocialRepository()..profileVisibility = ActivityVisibility.public;
    final activity = FakeActivityRepository(
      byUser: {
        'u2': [_post('new', 'החדש', hoursAgo: 1), _post('old', 'הישן', hoursAgo: 3)],
      },
    );
    await _pump(tester, '/u/dana', social: social, activity: activity, viewer: null);
    await tester.tap(find.text('פעילות'));
    await tester.pumpAndSettle();

    final bubbles = tester.widgetList<ChatBubble>(find.byType(ChatBubble)).toList();
    expect(bubbles.map((b) => b.message.item.id), ['new', 'old']);
    expect(bubbles.every((b) => !b.showAuthor), isTrue);
    expect(
      tester.getTopLeft(find.text('החדש')).dy,
      lessThan(tester.getTopLeft(find.text('הישן')).dy),
    );
  });

  testWidgets('the badge says which kind it is', (tester) async {
    final social = FakeSocialRepository()..profileBadge = 'chef';
    await _pump(tester, '/u/dana', social: social);
    expect(find.bySemanticsLabel('שף/ית מאומת/ת'), findsOneWidget);
    expect(find.bySemanticsLabel('יוצר/ת מאומת/ת'), findsNothing);
  });

  testWidgets('anonymous: no activity tab at all', (tester) async {
    final social = FakeSocialRepository()
      ..profileVisibility = ActivityVisibility.anonymous
      ..follows.add('u2');
    await _pump(tester, '/u/dana', social: social);
    expect(find.text('פעילות'), findsNothing);
  });

  testWidgets('your own activity says who sees it, and you can change that there', (tester) async {
    final activity = FakeActivityRepository(byUser: {sampleViewer.id: []});
    await _pump(tester, '/profile', activity: activity);
    await tester.tap(find.text('פעילות'));
    await tester.pumpAndSettle();

    expect(find.text('רק מי שעוקב אחריך רואה את זה'), findsOneWidget);
    expect(find.text('עוד אין כאן פעילות.'), findsOneWidget);

    await tester.tap(find.text('שינוי'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('כולם').last);
    await tester.pumpAndSettle();
    expect(activity.saved, [ActivityVisibility.public]);
    expect(find.text('כולם רואים את זה'), findsOneWidget);
  });
}
