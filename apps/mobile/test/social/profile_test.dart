import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  String location, {
  required FakeSocialRepository social,
  required FakeWebLinks links,
  Viewer? viewer = sampleViewer,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(FakeRecipeRepository(), viewer: viewer, social: social, links: links),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push(location);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('someone\'s profile shows the counts, the join date and that they follow you', (
    tester,
  ) async {
    final social = FakeSocialRepository()..followers.add('u2');
    await _pump(tester, '/u/dana', social: social, links: FakeWebLinks());
    expect(find.text('@dana'), findsOneWidget);
    expect(find.text('עוקב/ת אחריך'), findsOneWidget);
    expect(find.bySemanticsLabel('3 מתכונים'), findsOneWidget);
    expect(find.bySemanticsLabel('10 עוקבים'), findsOneWidget);
    expect(find.bySemanticsLabel('2 במעקב'), findsOneWidget);
    expect(find.textContaining('בקריספי מאז'), findsOneWidget);
  });

  testWidgets('no "follows you" chip when they don\'t', (tester) async {
    await _pump(tester, '/u/dana', social: FakeSocialRepository(), links: FakeWebLinks());
    expect(find.text('עוקב/ת אחריך'), findsNothing);
  });

  testWidgets('their links open in the browser, or are copied when none takes them', (
    tester,
  ) async {
    final links = FakeWebLinks();
    await _pump(tester, '/u/dana', social: FakeSocialRepository(), links: links);
    await tester.tap(find.bySemanticsLabel('Instagram: https://instagram.com/dana'));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://instagram.com/dana']);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return Future.value();
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    links.accept = false;
    await tester.tap(find.bySemanticsLabel('Instagram: https://instagram.com/dana'));
    await tester.pumpAndSettle();
    expect(copied, 'https://instagram.com/dana');
    expect(find.text('לא הצלחנו לפתוח את הקישור, אז העתקנו אותו.'), findsOneWidget);
  });

  testWidgets('sharing a profile hands its web address to the share sheet', (tester) async {
    final links = FakeWebLinks();
    await _pump(tester, '/u/dana', social: FakeSocialRepository(), links: links);
    // Sharing sits in the floating ⋮ menu at the top.
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('שיתוף הפרופיל'));
    await tester.pumpAndSettle();
    expect(links.shared, hasLength(1));
    expect(links.shared.single, contains('/@dana'));
  });

  testWidgets('following starts from what the server says and can be undone', (tester) async {
    final social = FakeSocialRepository()..follows.add('u2');
    await _pump(tester, '/u/dana', social: social, links: FakeWebLinks());
    expect(find.text('במעקב'), findsOneWidget);
    await tester.tap(find.text('במעקב'));
    await tester.pumpAndSettle();
    expect(social.follows, isEmpty);
    expect(find.text('מעקב'), findsOneWidget);
  });

  testWidgets('signed out, Follow leads to sign-in', (tester) async {
    await _pump(
      tester,
      '/u/dana',
      social: FakeSocialRepository(),
      links: FakeWebLinks(),
      viewer: null,
    );
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    expect(find.text('דיווח על המשתמש'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await tester.tap(find.text('מעקב'));
    await tester.pumpAndSettle();
    expect(find.text('התחברות'), findsWidgets);
  });

  testWidgets('your own profile tab offers editing and sharing', (tester) async {
    final links = FakeWebLinks();
    await _pump(tester, '/profile', social: FakeSocialRepository(), links: links);
    // On the sheet, and in the title bar that takes over once the photo scrolls away.
    expect(find.text('נועה כהן'), findsWidgets);
    expect(find.text('עריכת פרופיל'), findsOneWidget);
    expect(find.text('מעקב'), findsNothing);
    await tester.tap(find.byTooltip('שיתוף הפרופיל'));
    await tester.pumpAndSettle();
    expect(links.shared.single, contains('/@noa_cooks'));
  });
}
