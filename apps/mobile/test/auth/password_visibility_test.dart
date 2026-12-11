import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

void main() {
  for (final location in ['/login', '/register']) {
    testWidgets('$location shows and hides the password with an icon in the field', (tester) async {
      final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const CrispApp()),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go(location);
      await tester.pumpAndSettle();

      EditableText password() => tester.widget<EditableText>(
        find.descendant(
          of: find.widgetWithText(TextFormField, 'סיסמה'),
          matching: find.byType(EditableText),
        ),
      );

      expect(password().obscureText, isTrue);
      await tester.tap(find.byTooltip('הצגת הסיסמה'));
      await tester.pump();
      expect(password().obscureText, isFalse);
      await tester.tap(find.byTooltip('הסתרת הסיסמה'));
      await tester.pump();
      expect(password().obscureText, isTrue);
    });
  }
}
