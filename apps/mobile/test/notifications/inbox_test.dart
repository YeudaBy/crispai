import 'package:built_value/json_object.dart';
import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/notifications/notifications_repository.dart';
import 'package:crispai/features/notifications/notifications_screen.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

const _sarah = Author(id: 'u8', handle: 'sarah', displayName: 'שרה');
const _recipeId = '0b6f6b2e-4d1c-4f5e-9a3b-2c7d8e9f0a1b';

InboxItem _item(String id, InboxKind kind, {bool read = false, String? excerpt}) => InboxItem(
  id: id,
  kind: kind,
  read: read,
  createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  actor: _sarah,
  recipeTitle: 'עוגת שמרים',
  excerpt: excerpt,
  location: kind == InboxKind.follow ? '/u/sarah' : null,
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeNotificationsRepository inbox, {
  Viewer? viewer = sampleViewer,
  String at = '/notifications',
}) async {
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer, inbox: inbox),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).go(at);
  await tester.pumpAndSettle();
  return container;
}

api.NotificationOut _out(
  api.NotificationType type, {
  Map<String, Object?> data = const {},
  String? entityType,
  String? entityId,
  bool withActor = true,
}) => api.NotificationOut(
  (b) => b
    ..id = 'n1'
    ..type = type
    ..entityType = entityType
    ..entityId = entityId
    ..data = JsonObject(data)
    ..read = false
    ..createdAt = DateTime.utc(2026, 12, 1)
    ..actor = withActor
        ? (api.UserSummaryBuilder()
            ..id = 'u8'
            ..handle = 'sarah'
            ..displayName = 'שרה'
            ..defaultAvatar = api.DefaultAvatar.pot
            ..isVerifiedCreator = false)
        : null,
);

void main() {
  testWidgets('lists notifications in the website wording, with a dot on unread ones', (
    tester,
  ) async {
    final inbox = FakeNotificationsRepository(
      items: [
        _item('a', InboxKind.comment, excerpt: 'נראה מעולה'),
        _item('b', InboxKind.follow, read: true),
      ],
    );
    await _pump(tester, inbox);

    expect(find.textContaining('שרה הגיב/ה על', findRichText: true), findsOneWidget);
    expect(find.textContaining('עוגת שמרים', findRichText: true), findsOneWidget);
    expect(find.textContaining('נראה מעולה'), findsOneWidget);
    expect(find.text('שרה התחיל/ה לעקוב אחריך'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('לא נקרא')), findsOneWidget);
    expect(find.text('סימון הכול כנקרא'), findsOneWidget);
  });

  testWidgets('"mark all as read" clears every dot', (tester) async {
    final inbox = FakeNotificationsRepository(
      items: [_item('a', InboxKind.like), _item('b', InboxKind.cooked)],
    );
    await _pump(tester, inbox);

    await tester.tap(find.text('סימון הכול כנקרא'));
    await tester.pumpAndSettle();
    expect(inbox.marked, [null]);
    expect(find.bySemanticsLabel(RegExp('לא נקרא')), findsNothing);
    expect(find.text('סימון הכול כנקרא'), findsNothing);
  });

  testWidgets('opening an unread row marks just that one read', (tester) async {
    final inbox = FakeNotificationsRepository(
      items: [_item('a', InboxKind.follow), _item('b', InboxKind.like)],
    );
    await _pump(tester, inbox);

    await tester.tap(find.text('שרה התחיל/ה לעקוב אחריך'));
    await tester.pumpAndSettle();
    expect(inbox.marked, [
      ['a'],
    ]);
  });

  testWidgets('an empty inbox says so', (tester) async {
    await _pump(tester, FakeNotificationsRepository());
    expect(find.text('שקט במטבח'), findsOneWidget);
  });

  testWidgets('signed out, it asks people to sign in', (tester) async {
    await _pump(tester, FakeNotificationsRepository(), viewer: null);
    expect(find.text('התחברו כדי לראות מי הגיב, עקב או בישל מתכון שלכם.'), findsOneWidget);
  });

  testWidgets('the home bell shows the unread count and opens the inbox', (tester) async {
    final inbox = FakeNotificationsRepository(
      items: [_item('a', InboxKind.like), _item('b', InboxKind.cooked)],
    );
    await _pump(tester, inbox, at: '/');

    expect(find.bySemanticsLabel('התראות, 2 חדשות'), findsOneWidget);
    await tester.tap(find.byType(NotificationBell));
    await tester.pumpAndSettle();
    expect(find.text('סימון הכול כנקרא'), findsOneWidget);
  });

  test('links follow the website: recipe, fork copy, profile, team message', () {
    expect(
      inboxItemFrom(_out(api.NotificationType.like, data: {'recipe_id': _recipeId})).location,
      '/r/$_recipeId',
    );
    expect(
      inboxItemFrom(_out(api.NotificationType.fork, entityType: 'recipe', entityId: _recipeId))
          .location,
      '/r/$_recipeId',
    );
    expect(inboxItemFrom(_out(api.NotificationType.follow)).location, '/u/sarah');

    final news = inboxItemFrom(
      _out(
        api.NotificationType.system,
        entityType: 'announcement',
        data: {'title': 'חדש בקריספי', 'body': 'רשימת קניות', 'url': '//evil.example'},
        withActor: false,
      ),
    );
    expect(news.kind, InboxKind.announcement);
    expect(news.title, 'חדש בקריספי');
    expect(news.body, 'רשימת קניות');
    expect(news.location, isNull);
  });
}
