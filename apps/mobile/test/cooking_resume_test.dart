import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/cooking/cooking_progress.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
    );
  });

  late LocalDatabase db;
  late FakeCookingSessionRemote remote;

  Future<ProviderContainer> cook(WidgetTester tester, {Viewer? viewer = sampleViewer}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: fakeOverrides(
        FakeRecipeRepository(),
        viewer: viewer,
        db: db,
        cooking: remote,
        clock: FakeClockTimers()..accept = false,
      ),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).push('/r/r1/cook');
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> leave(WidgetTester tester, ProviderContainer container) async {
    await tester.pump(const Duration(seconds: 2)); // let the save run
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
  }

  setUp(() {
    db = LocalDatabase(NativeDatabase.memory());
    remote = FakeCookingSessionRemote();
  });

  testWidgets('cooking resumes at the same step with its timer still running', (tester) async {
    var container = await cook(tester);
    await tester.tap(find.text('10 דק׳'));
    await tester.pump();
    await tester.tap(find.text('הבא'));
    await tester.pumpAndSettle();
    expect(find.text('שלב 2 מתוך 2'), findsOneWidget);
    await leave(tester, container);
    expect(remote.sessions['r1']!.currentStepId, 's2');
    expect(remote.sessions['r1']!.timers.single.timerId, 't1');

    container.read(routerProvider).push('/r/r1/cook');
    await tester.pumpAndSettle();
    expect(find.text('שלב 2 מתוך 2'), findsOneWidget);
    expect(find.text('ממשיכים מהמקום שבו עצרתם.'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^9:\d\d$')), findsOneWidget); // still counting down
    await leave(tester, container);
  });

  testWidgets('"start over" forgets the progress', (tester) async {
    final container = await cook(tester);
    await tester.tap(find.text('הבא'));
    await tester.pumpAndSettle();
    await leave(tester, container);

    container.read(routerProvider).push('/r/r1/cook');
    await tester.pumpAndSettle();
    await tester.tap(find.text('מההתחלה'));
    await tester.pumpAndSettle();
    expect(find.text('שלב 1 מתוך 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(remote.sessions, isEmpty);
    await leave(tester, container);
  });

  testWidgets('finishing the recipe clears the progress', (tester) async {
    final container = await cook(tester);
    await tester.tap(find.text('הבא'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(remote.sessions, isNotEmpty);
    await tester.tap(find.text('הבא'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(remote.sessions, isEmpty);
    await leave(tester, container);
  });

  testWidgets('offline, progress resumes from the device', (tester) async {
    remote.offline = true;
    final container = await cook(tester, viewer: null);
    await tester.tap(find.text('הבא'));
    await tester.pumpAndSettle();
    await leave(tester, container);
    container.read(routerProvider).push('/r/r1/cook');
    await tester.pumpAndSettle();
    expect(find.text('שלב 2 מתוך 2'), findsOneWidget);
    await leave(tester, container);
  });

  test('the newer of the device and server copies wins', () async {
    final store = CookingProgressStore(
      db,
      remote,
      () => 'u1',
      now: () => DateTime.utc(2026, 12, 1, 10),
    );
    await store.save('r1', CookingProgress(currentStepId: 's1', updatedAt: DateTime.utc(2026)));
    remote.sessions['r1'] = CookingProgress(
      currentStepId: 's2',
      updatedAt: DateTime.utc(2026, 12, 1, 11), // another device, later
    );
    expect((await store.load('r1'))!.currentStepId, 's2');
    remote.offline = true;
    expect((await store.load('r1'))!.currentStepId, 's1');
  });
}
