import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crispai/app/controls.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<FakeWebLinks> _pump(WidgetTester tester, String route, {bool accept = true}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final links = FakeWebLinks()..accept = accept;
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), links: links),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  container.read(routerProvider).go(route);
  await tester.pumpAndSettle();
  return links;
}

void main() {
  for (final route in ['/register', '/login']) {
    testWidgets('$route links the terms and the privacy policy', (tester) async {
      final links = await _pump(tester, route);
      expect(find.textContaining('אתם מסכימים לתנאי השימוש'), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(AppLink, 'מדיניות הפרטיות'));
      await tester.tap(find.widgetWithText(AppLink, 'מדיניות הפרטיות'));
      await tester.tap(find.widgetWithText(AppLink, 'תנאי השימוש'));
      await tester.pump();

      expect(links.opened, ['/privacy', '/terms']);
    });
  }

  testWidgets('says so when no browser can open the page', (tester) async {
    await _pump(tester, '/register', accept: false);
    await tester.ensureVisible(find.widgetWithText(AppLink, 'תנאי השימוש'));
    await tester.tap(find.widgetWithText(AppLink, 'תנאי השימוש'));
    await tester.pump();
    expect(find.text('לא הצלחנו לפתוח את הדף. אפשר לקרוא אותו באתר של CrispAI.'), findsOneWidget);
  });
}
