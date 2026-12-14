import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  return container;
}

String _location(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  testWidgets('back from another tab returns to Home instead of closing the app', (tester) async {
    final container = await _pumpApp(tester);
    container.read(routerProvider).go('/search');
    await tester.pumpAndSettle();
    expect(_location(container), '/search');

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue, reason: 'the app must not exit');
    expect(_location(container), '/');
  });

  testWidgets('back from a pushed page returns to the page under it', (tester) async {
    final container = await _pumpApp(tester);
    container.read(routerProvider).push('/r/r1');
    await tester.pumpAndSettle();

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue);
    expect(_location(container), '/');
  });

  testWidgets('back on Home is left to the system', (tester) async {
    final container = await _pumpApp(tester);
    expect(_location(container), '/');
    // The framework lets the platform close the app: no route, no tab switch handles it.
    expect(container.read(routerProvider).canPop(), isFalse);
    expect(find.byType(PopScope), findsWidgets);
    final scope = tester.widget<PopScope>(find.byType(PopScope).first);
    expect(scope.canPop, isTrue);
  });
}
