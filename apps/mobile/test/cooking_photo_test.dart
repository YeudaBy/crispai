import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<void> startTimer(WidgetTester tester, RecipeDetail recipe) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeRecipeRepository()..detail = recipe;
  final container = ProviderContainer(overrides: fakeOverrides(repo));
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push('/r/r1/cook');
  await tester.pumpAndSettle();
  await tester.tap(find.text('10 דק׳'));
  await tester.pump();
}

void main() {
  testWidgets('running timers sit on the recipe photo, in light text', (tester) async {
    final withPhoto = RecipeDetail.fromJson(
      sampleRecipe.toJson()..['cover_url'] = 'https://cdn.example/r1.webp',
    );
    await startTimer(tester, withPhoto);
    expect(find.byType(ImageFiltered), findsOneWidget);
    final label = find.text('שלב 1');
    expect(Theme.of(tester.element(label)).brightness, Brightness.dark);
  });

  testWidgets('with no photo the timers sit on a plain surface', (tester) async {
    await startTimer(tester, sampleRecipe);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.text('שלב 1'), findsOneWidget);
  });
}
