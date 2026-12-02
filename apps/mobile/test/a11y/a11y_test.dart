import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/editor/draft_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

/// Screens checked against Flutter's accessibility guidelines and at large text sizes.
const screens = [
  '/',
  '/search',
  '/saved',
  '/profile',
  '/r/r1',
  '/r/r1/cook',
  '/r/r1/comments',
  '/u/dana',
  '/drafts',
  '/editor',
];

/// Contrast checks sample the pixels behind text, so content must not sit under floating
/// controls (the cooking button, the nav bar): check on a tall screen.
const tall = Size(390, 1600);

Future<ProviderContainer> pumpAt(
  WidgetTester tester,
  String location, {
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  if (location == '/editor') {
    // The editor needs a draft on the device.
    final draft = await tester.runAsync(
      () => container
          .read(draftStoreProvider)
          .create(
            ownerId: sampleViewer.id,
            form: const DraftForm(title: 'שקשוקה', ingredients: '6 ביצים', steps: 'מבשלים.'),
          ),
    );
    container.read(routerProvider).go('/drafts/${draft!.localId}');
    await tester.pumpAndSettle();
  } else if (location != '/') {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  return container;
}

void main() {
  // Cooking mode keeps the screen on; answer the plugin channel the way the platform would.
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
    );
  });

  for (final location in screens) {
    testWidgets('$location meets tap-target, label and contrast guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAt(tester, location, size: tall);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('$location keeps text contrast in dark mode', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAt(tester, location, brightness: Brightness.dark, size: tall);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    // An overflow is reported as a test failure by the framework.
    testWidgets('$location lays out at 200 % text size', (tester) async {
      await pumpAt(tester, location, textScale: 2);
    });
  }
}
