import 'package:crispai/app/motion_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // An Ink background paints on its nearest Material. When that was the page's Material, the
  // home screen's mood pills and recipe-of-the-week card were drawn where they sat before the
  // rows above them loaded, off their own tiles.
  testWidgets('an Ink background in a pressable tile paints on the tile, and moves with it', (
    tester,
  ) async {
    final gap = ValueNotifier<double>(0);
    addTearDown(gap.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<double>(
            valueListenable: gap,
            builder: (_, height, _) => Column(
              children: [
                SizedBox(height: height),
                PressScale(
                  onTap: () {},
                  child: Ink(
                    width: 120,
                    height: 48,
                    decoration: const BoxDecoration(color: Color(0xFF222222)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final material = find.ancestor(of: find.byType(Ink), matching: find.byType(Material)).first;
    expect(
      find.descendant(of: find.byType(PressScale), matching: material),
      findsOneWidget,
      reason: 'the Ink must paint on a Material inside the tile, not on the page',
    );

    final before = tester.getTopLeft(material);
    gap.value = 100;
    await tester.pump();
    expect(tester.getTopLeft(material), before + const Offset(0, 100));
    expect(tester.getTopLeft(material), tester.getTopLeft(find.byType(Ink)));
  });
}
