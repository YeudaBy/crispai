import 'package:crispai/app/app.dart';
import 'package:crispai/app/appearance.dart';
import 'package:crispai/app/palette.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/app/toasts.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/settings/units.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Brightness device = Brightness.light,
  FakeUnitsRepository? units,
}) async {
  tester.platformDispatcher.platformBrightnessTestValue = device;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer, units: units),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  return container;
}

Color _pageColor(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).last)).scaffoldBackgroundColor;

void main() {
  testWidgets('the profile opens settings, and dark mode turns the page near-black', (
    tester,
  ) async {
    final container = await _pump(tester);
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('הגדרות חשבון'));
    await tester.pumpAndSettle();
    expect(find.text('מראה'), findsOneWidget);
    expect(_pageColor(tester), AppPalette.light.bg);

    await tester.scrollUntilVisible(
      find.text('כהה'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('כהה'));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect((container.read(appearanceStoreProvider) as MemoryAppearanceStore).mode, ThemeMode.dark);
    expect(_pageColor(tester), AppPalette.dark.bg);

    await tester.tap(find.text('אוטומטי'));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(_pageColor(tester), AppPalette.light.bg);
  });

  testWidgets('settings is reachable when signed out, without account actions', (tester) async {
    final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('הגדרות חשבון'));
    await tester.pumpAndSettle();
    expect(find.text('מראה'), findsOneWidget);
    expect(find.text('מחיקת החשבון'), findsNothing);
  });

  testWidgets('the profile tab has its own entries for the profile and the account', (
    tester,
  ) async {
    const viewer = Viewer(
      id: 'u1',
      handle: 'noa_cooks',
      displayName: 'נועה כהן',
      emailVerified: true,
      email: 'noa@example.com',
      bio: 'אופה לחם בשבת',
    );
    final container = ProviderContainer(
      overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    expect(find.text('אופה לחם בשבת'), findsOneWidget);

    await tester.tap(find.text('עריכת פרופיל'));
    await tester.pumpAndSettle();
    final bio = find.widgetWithText(TextField, 'כמה מילים עליכם');
    await tester.scrollUntilVisible(bio, 200, scrollable: find.byType(Scrollable).first);
    expect(bio, findsOneWidget);
    expect(find.text('noa@example.com'), findsNothing); // the email is an account thing

    container.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('noa@example.com'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'שם משתמש'), findsNothing); // a profile thing
  });

  testWidgets('an error toast can be swiped aside', (tester) async {
    await _pump(tester);
    final toaster = AppToaster.of(tester.element(find.byType(Scaffold).last));
    toaster.error('משהו השתבש');
    await tester.pumpAndSettle();
    expect(find.text('משהו השתבש'), findsOneWidget);

    await tester.drag(find.text('משהו השתבש'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('משהו השתבש'), findsNothing);
  });

  testWidgets('a message toast closes by itself', (tester) async {
    await _pump(tester);
    AppToaster.of(tester.element(find.byType(Scaffold).last)).message('נשמר');
    await tester.pumpAndSettle();
    expect(find.text('נשמר'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('נשמר'), findsNothing);
  });

  testWidgets('units are saved on the account at once', (tester) async {
    final units = FakeUnitsRepository();
    final container = await _pump(tester, units: units);
    container.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('יחידות מידה'), findsOneWidget);
    expect(find.textContaining('בגרמים'), findsOneWidget);

    await tester.tap(find.text('אמריקאי'));
    await tester.pumpAndSettle();
    expect(units.saved, [Units.imperial]);
    expect(container.read(sessionProvider).value?.units, Units.imperial);
    expect(find.textContaining('באונקיות'), findsOneWidget);
  });

  testWidgets('a failed units save goes back and says so', (tester) async {
    final container = await _pump(tester, units: FakeUnitsRepository(fail: true));
    container.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.text('אמריקאי'));
    await tester.pumpAndSettle();
    expect(container.read(sessionProvider).value?.units, Units.metric);
    expect(find.textContaining('בגרמים'), findsOneWidget);
  });
}
