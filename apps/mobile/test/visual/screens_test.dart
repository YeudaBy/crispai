// Renders the main screens to PNG files for a visual review, in light and dark, with the real
// Heebo font. Skipped unless SCREENSHOTS=1:
//   SCREENSHOTS=1 flutter test test/visual/screens_test.dart
// The files land in build/screens/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/app/toasts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const screens = {
  'home': '/',
  'search': '/search',
  'saved': '/saved',
  'profile': '/profile',
  'settings': '/settings',
  'edit-profile': '/settings/profile',
  'recipe': '/r/r1',
  'cook': '/r/r1/cook',
  'comments': '/r/r1/comments',
  'user': '/u/dana',
  'drafts': '/drafts',
  'notifications': '/notifications',
  'shopping': '/shopping',
  'login': '/login',
  'register': '/register',
  'forgot': '/forgot-password',
};

Future<void> _loadFonts() async {
  final heebo = FontLoader('Heebo');
  for (final weight in [400, 500, 600]) {
    heebo.addFont(rootBundle.load('assets/fonts/Heebo-$weight.ttf'));
  }
  await heebo.load();
}

Future<void> _save(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final file = File('build/screens/$name.png')..createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}

final _shotKey = GlobalKey();

void main() {
  final enabled = Platform.environment['SCREENSHOTS'] == '1';
  setUpAll(() async {
    if (enabled) await _loadFonts();
  });
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
    );
  });

  for (final brightness in Brightness.values) {
    for (final signedIn in [true, false]) {
      for (final MapEntry(key: name, value: location) in screens.entries) {
        if (!signedIn && !{'profile', 'login', 'register', 'forgot', 'settings'}.contains(name)) continue;
        if (signedIn && {'login', 'register', 'forgot'}.contains(name)) continue;
        final label = '${brightness.name}-${signedIn ? '' : 'out-'}$name';
        testWidgets(label, skip: !enabled, (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
          addTearDown(tester.view.reset);
          final container = ProviderContainer(
            overrides: fakeOverrides(
              FakeRecipeRepository(),
              viewer: signedIn ? sampleViewer : null,
              inbox: FakeNotificationsRepository(items: sampleInbox()),
              shopping: FakeShoppingRepository(items: sampleShopping()),
              mine: FakeMyRecipesRepository(items: sampleMyRecipes()),
            ),
          );
          addTearDown(container.dispose);
          await tester.pumpWidget(
            RepaintBoundary(
              key: _shotKey,
              child: UncontrolledProviderScope(container: container, child: const CrispApp()),
            ),
          );
          await tester.pumpAndSettle();
          if (location != '/') {
            container.read(routerProvider).go(location);
            await tester.pumpAndSettle();
          }
          // SVG icons decode asynchronously.
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
          await tester.pumpAndSettle();
          await _save(tester, label);
        });
      }
    }
    testWidgets('${brightness.name}-home-scrolled', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      // Down to the recipe of the week.
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-home-scrolled');
    });
    testWidgets('${brightness.name}-recipe-steps', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).push('/r/r1');
      await tester.pumpAndSettle();
      await tester.tap(find.text('שלבים · 2'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-recipe-steps');
    });
    testWidgets('${brightness.name}-toast', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go('/register');
      await tester.pumpAndSettle();
      AppToaster.of(tester.element(find.byType(Scaffold).last))
          .error('ההתחברות עם Google לא הושלמה. אפשר לנסות שוב או להיכנס עם אימייל.');
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-toast');
    });
    testWidgets('${brightness.name}-filters', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go('/search');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('סינון'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('טבעוני'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-filters');
    });
  }
}
