import 'package:crispai/app/app.dart';
import 'package:crispai/features/updates/app_updates.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';
import 'fake_updates.dart';

void main() {
  testWidgets('a downloaded update shows an install prompt that installs it', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final updates = FakeAppUpdates(
      info: const UpdateInfo(
        availability: UpdateAvailability.available,
        installStatus: InstallStatus.downloaded,
      ),
    );
    final container = ProviderContainer(
      overrides: [
        ...fakeOverrides(FakeRecipeRepository()),
        appUpdatesProvider.overrideWithValue(updates),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('גרסה חדשה של CrispAI מחכה להתקנה. האפליקציה תיסגר ותיפתח מחדש.'),
      findsOneWidget,
    );
    await tester.tap(find.text('להתקין'));
    await tester.pumpAndSettle();
    expect(updates.completes, 1);

    // Coming back to the app checks Play again and brings the prompt back.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(updates.checks, 2);
    expect(
      find.text('גרסה חדשה של CrispAI מחכה להתקנה. האפליקציה תיסגר ותיפתח מחדש.'),
      findsOneWidget,
    );
  });
}
