import 'package:crispai/app/app.dart';
import 'package:crispai/app/controls.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/home/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required FakeAuthRecovery recovery,
  Viewer? viewer,
  String? route,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  forgetHomeSnapshots();
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer, recovery: recovery),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  if (route != null) container.read(routerProvider).go(route);
  await tester.pumpAndSettle();
  return container;
}

const _unverified = Viewer(
  id: 'u2',
  handle: 'new_cook',
  displayName: 'דנה לוי',
  emailVerified: false,
  defaultAvatar: 'whisk',
);

void main() {
  testWidgets('sign-in links to the password reset, which asks for a link', (tester) async {
    final recovery = FakeAuthRecovery();
    await _pump(tester, recovery: recovery, route: '/login');

    await tester.tap(find.widgetWithText(AppLink, 'שכחתם סיסמה?'));
    await tester.pumpAndSettle();
    expect(find.text('נשלח אליכם קישור לבחירת סיסמה חדשה.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), ' noa@example.com ');
    await tester.tap(find.text('שליחת קישור'));
    await tester.pumpAndSettle();

    expect(recovery.resetsFor, [' noa@example.com ']);
    expect(find.textContaining('אם קיים חשבון עם הכתובת הזו'), findsOneWidget);
    expect(find.text('שליחת קישור'), findsNothing);

    await tester.tap(find.widgetWithText(AppLink, 'חזרה להתחברות'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppLink, 'שכחתם סיסמה?'), findsOneWidget);
  });

  testWidgets('the reset asks for a real address before sending', (tester) async {
    final recovery = FakeAuthRecovery();
    await _pump(tester, recovery: recovery, route: '/forgot-password');

    await tester.enterText(find.byType(TextFormField), 'noa');
    await tester.tap(find.text('שליחת קישור'));
    await tester.pumpAndSettle();

    expect(find.text('כתובת האימייל לא נראית תקינה.'), findsOneWidget);
    expect(recovery.resetsFor, isEmpty);
  });

  testWidgets('a failed reset says so and keeps the form', (tester) async {
    await _pump(
      tester,
      recovery: FakeAuthRecovery(fail: Exception('offline')),
      route: '/forgot-password',
    );

    await tester.enterText(find.byType(TextFormField), 'noa@example.com');
    await tester.tap(find.text('שליחת קישור'));
    await tester.pumpAndSettle();

    expect(find.textContaining('אם קיים חשבון'), findsNothing);
    expect(find.text('שליחת קישור'), findsOneWidget);
  });

  testWidgets('home asks an unconfirmed account to confirm, and resends the link', (tester) async {
    final recovery = FakeAuthRecovery();
    await _pump(tester, recovery: recovery, viewer: _unverified);

    expect(find.text('אמתו את כתובת המייל כדי לפרסם מתכונים ולהגיב.'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppLink, 'שליחה מחדש'));
    await tester.pumpAndSettle();

    expect(recovery.resends, 1);
    expect(find.text('שלחנו קישור חדש.'), findsOneWidget);
    expect(find.widgetWithText(AppLink, 'שליחה מחדש'), findsNothing);
  });

  testWidgets('home shows no banner once the email is confirmed', (tester) async {
    await _pump(tester, recovery: FakeAuthRecovery(), viewer: sampleViewer);
    expect(find.text('אמתו את כתובת המייל כדי לפרסם מתכונים ולהגיב.'), findsNothing);
  });
}
