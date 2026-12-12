import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/cooking/cook_text_size.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  group('text size math', () {
    test('a pinch follows the spread of the fingers and stays in range', () {
      expect(pinchCookText(1, 100, 150), 1.5);
      expect(pinchCookText(1, 100, 10), minCookText);
      expect(pinchCookText(2, 100, 400), maxCookText);
      expect(pinchCookText(1.3, 0, 50), 1.3);
    });

    test('the buttons step to the next stop, also from between stops', () {
      expect(stepCookText(1, 1), 1.25);
      expect(stepCookText(1, -1), 0.8);
      expect(stepCookText(1.4, 1), 1.5);
      expect(stepCookText(1.4, -1), 1.25);
      expect(stepCookText(maxCookText, 1), maxCookText);
      expect(stepCookText(minCookText, -1), minCookText);
    });
  });

  group('chef mode', () {
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
        (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
      );
    });

    Future<MemoryCookTextStore> cook(WidgetTester tester, {double saved = 1}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = MemoryCookTextStore(saved);
      final container = ProviderContainer(
        overrides: fakeOverrides(
          FakeRecipeRepository(),
          viewer: sampleViewer,
          db: LocalDatabase(NativeDatabase.memory()),
          clock: FakeClockTimers()..accept = false,
          cookText: store,
        ),
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const CrispApp()),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).push('/r/r1/cook');
      await tester.pumpAndSettle();
      return store;
    }

    double scaleOf(WidgetTester tester, String text) =>
        MediaQuery.textScalerOf(tester.element(find.text(text))).scale(1);

    testWidgets('two fingers pinch the step text bigger without turning the page', (tester) async {
      final store = await cook(tester);
      expect(scaleOf(tester, 'שלב 1 מתוך 2'), 1);

      final center = tester.getCenter(find.byType(PageView));
      final a = await tester.startGesture(center - const Offset(50, 0), pointer: 1);
      final b = await tester.startGesture(center + const Offset(50, 0), pointer: 2);
      await tester.pump();
      await a.moveBy(const Offset(-25, 0));
      await b.moveBy(const Offset(25, 0));
      await tester.pump();
      await a.up();
      await b.up();
      await tester.pumpAndSettle();

      expect(scaleOf(tester, 'שלב 1 מתוך 2'), 1.5);
      expect(store.scale, 1.5);
      expect(find.text('שלב 1 מתוך 2'), findsOneWidget); // still the first step
    });

    testWidgets('the size buttons step it and the size comes back next time', (tester) async {
      final store = await cook(tester, saved: 1.25);
      expect(scaleOf(tester, 'שלב 1 מתוך 2'), 1.25);

      await tester.tap(find.byTooltip('הגדלת הטקסט'));
      await tester.pumpAndSettle();
      expect(scaleOf(tester, 'שלב 1 מתוך 2'), 1.5);
      expect(store.scale, 1.5);

      await tester.tap(find.byTooltip('הקטנת הטקסט'));
      await tester.tap(find.byTooltip('הקטנת הטקסט'));
      await tester.pumpAndSettle();
      expect(scaleOf(tester, 'שלב 1 מתוך 2'), 1);
    });
  });
}
