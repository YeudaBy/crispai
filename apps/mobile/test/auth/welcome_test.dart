import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/activity/activity_repository.dart';
import 'package:crispai/features/auth/welcome_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required FakeWelcomeRepository welcome,
  FakeActivityRepository? activity,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(
      FakeRecipeRepository(),
      viewer: sampleViewer,
      welcome: welcome,
      activity: activity,
    ),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).go('/welcome');
  await tester.pumpAndSettle();
  return container;
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

void main() {
  testWidgets('the welcome step saves mail, team news and activity, then goes home', (
    tester,
  ) async {
    final welcome = FakeWelcomeRepository();
    final activity = FakeActivityRepository();
    final container = await _pump(tester, welcome: welcome, activity: activity);
    expect(find.text('ברוכים הבאים לקריספי'), findsOneWidget);

    await tester.tap(find.text('מייל כשמגיבים על מתכון שלי או עונים לי'));
    await tester.tap(find.text('במייל'));
    await tester.tap(find.text('כולם'));
    await tester.pump();
    await tester.tap(find.text('שמירה והמשך'));
    await tester.pumpAndSettle();

    expect(welcome.saved.single, (emailReplies: true, teamPush: false, teamEmail: true));
    expect(activity.saved, [ActivityVisibility.public]);
    expect(_location(container), '/');
  });

  testWidgets('skipping saves nothing', (tester) async {
    final welcome = FakeWelcomeRepository();
    final container = await _pump(tester, welcome: welcome);
    await tester.tap(find.text('דילוג, אחליט אחר כך'));
    await tester.pumpAndSettle();
    expect(welcome.saved, isEmpty);
    expect(_location(container), '/');
  });

  testWidgets('a failed save stays on the step and says so', (tester) async {
    final container = await _pump(tester, welcome: FakeWelcomeRepository(fail: true));
    await tester.tap(find.text('שמירה והמשך'));
    await tester.pumpAndSettle();
    expect(find.text('לא הצלחנו לשמור. אפשר לנסות שוב או לדלג.'), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(_location(container), '/welcome');
  });
}
