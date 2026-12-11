import 'package:crispai/app/app.dart';
import 'package:crispai/app/floating_nav.dart';
import 'package:crispai/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

/// Regression: on the profile tab the "new recipe" button sat half under the floating nav
/// bar. Nothing a person can press may overlap the bar, on any tab, with or without a
/// gesture-navigation inset.
void main() {
  const tabs = ['/', '/search', '/saved', '/profile'];
  for (final bottomInset in [0.0, 24.0]) {
    for (final location in tabs) {
      testWidgets('$location keeps buttons clear of the nav bar (inset $bottomInset)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(bottom: bottomInset);
        tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
        addTearDown(tester.view.reset);
        final container = ProviderContainer(
          overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(container: container, child: const CrispApp()),
        );
        await tester.pumpAndSettle();
        container.read(routerProvider).go(location);
        await tester.pumpAndSettle();

        final navPill = find.descendant(
          of: find.byType(FloatingNavBar),
          matching: find.byType(Material),
        );
        final nav = tester.getRect(navPill.first);
        for (final fab in find.byType(FloatingActionButton).evaluate()) {
          final rect = tester.getRect(find.byWidget(fab.widget));
          expect(
            rect.bottom <= nav.top,
            isTrue,
            reason: 'button at $rect overlaps the nav bar at $nav',
          );
        }
      });
    }
  }
}
