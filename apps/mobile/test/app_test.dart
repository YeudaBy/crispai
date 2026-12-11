import 'package:crispai/app/app.dart';
import 'package:crispai/app/floating_nav.dart';
import 'package:crispai/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<ProviderContainer> pumpApp(WidgetTester tester, Size size, {FakeClockTimers? clock}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), clock: clock),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('phones get a floating navigation bar and RTL layout', (tester) async {
    await pumpApp(tester, const Size(390, 844));
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('מהיר לאמצע השבוע'), findsOneWidget);
    expect(find.text('מתכון 0'), findsWidgets);
    final direction = Directionality.of(tester.element(find.byType(FloatingNavBar)));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('tablets get a navigation rail and a multi-column grid', (tester) async {
    final container = await pumpApp(tester, const Size(1024, 768));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsNothing);
    container.read(routerProvider).push('/feed/trending');
    await tester.pumpAndSettle();
    final first = tester.getCenter(find.text('מתכון 0'));
    final second = tester.getCenter(find.text('מתכון 1'));
    expect(first.dy, closeTo(second.dy, 1)); // same row
  });

  testWidgets('recipe page is two-pane on tablets and stacked on phones', (tester) async {
    for (final (size, sideBySide) in [
      (const Size(1024, 768), true),
      (const Size(390, 844), false),
    ]) {
      final container = await pumpApp(tester, size);
      container.read(routerProvider).push('/r/r1');
      await tester.pumpAndSettle();
      expect(find.text('מתחילים להכין'), findsOneWidget);
      if (sideBySide) {
        final ingredients = tester.getTopLeft(find.text('מצרכים'));
        final steps = tester.getTopLeft(find.text('אופן ההכנה'));
        expect((ingredients.dy - steps.dy).abs() < 1, isTrue, reason: '$size');
        expect(find.text('שלבים · 2'), findsNothing); // no switch on a tablet
      } else {
        // A phone shows one half at a time: the ingredients first, the steps a tap away.
        expect(find.text('אופן ההכנה'), findsNothing);
        await tester.tap(find.text('שלבים · 2'));
        await tester.pumpAndSettle();
        expect(find.text('אופן ההכנה'), findsOneWidget);
        expect(find.text('2 כפות שמן זית'), findsNothing);
      }
    }
  });

  testWidgets('cooking mode pages through steps and starts timers', (tester) async {
    final clock = FakeClockTimers();
    final container = await pumpApp(tester, const Size(390, 844), clock: clock);
    container.read(routerProvider).push('/r/r1/cook');
    await tester.pumpAndSettle();
    expect(find.text('שלב 1 מתוך 2'), findsOneWidget);
    expect(find.text('2 כפות שמן זית'), findsOneWidget);
    await tester.tap(find.text('10 דק׳'));
    await tester.pump();
    // The tray lists the running timer, named after its step, counting down from ~10:00.
    expect(find.text('שלב 1'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^(10:00|9:5\d)$')), findsOneWidget);
    // The same timer goes to the phone's Clock app so it rings even if the app is closed.
    expect(clock.started.single.$1, const Duration(minutes: 10));
    expect(clock.started.single.$2, 'CrispAI: שלב 1');
    expect(find.textContaining('הטיימר נוסף גם לשעון'), findsOneWidget);
    await tester.tap(find.text('הבא'));
    await tester.pumpAndSettle();
    expect(find.text('שלב 2 מתוך 2'), findsOneWidget);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
  });
}
