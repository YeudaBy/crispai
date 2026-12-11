import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

class _DeviceCopyRepository extends FakeRecipeRepository {
  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async =>
      sampleRecipe.copyWith(fromDevice: true);
}

void main() {
  testWidgets('a recipe shown from the device says so', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: fakeOverrides(_DeviceCopyRepository()));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).push('/r/r1');
    await tester.pumpAndSettle();
    expect(find.text('אין חיבור לרשת. מוצג העותק השמור במכשיר.'), findsOneWidget);
    expect(find.text('מתחילים להכין'), findsOneWidget); // cooking still works
  });
}
