import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:crispai/app/theme.dart';
import 'package:crispai/features/search/category_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<List<String?>> _pump(WidgetTester tester) async {
  final picked = <String?>[];
  String? value;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CategoryRow(
              options: const [('soup', 'מרקים'), ('baking', 'מאפים ולחמים')],
              value: value,
              anyLabel: 'כל הקטגוריות',
              onChanged: (slug) {
                picked.add(slug);
                setState(() => value = slug);
              },
            ),
          ),
        ),
      ),
    ),
  );
  return picked;
}

bool _selected(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).flagsCollection.isSelected == Tristate.isTrue;

void main() {
  test('every category the API knows has its own icon', () {
    // The slugs come from the API's reference data, so a new category shows up here.
    final source = File('../api/app/modules/taxonomy/reference_data.py').readAsStringSync();
    final block = source.substring(source.indexOf('CATEGORIES'), source.indexOf('CUISINES'));
    final slugs = RegExp(r'\("([a-z_]+)",').allMatches(block).map((m) => m[1]).toSet();
    expect(slugs, isNotEmpty);
    expect(categoryIcons.keys.toSet(), slugs);
  });

  testWidgets('a tile picks its category, and screen readers hear which one is on', (tester) async {
    final semantics = tester.ensureSemantics();
    final picked = await _pump(tester);

    expect(_selected(tester, 'כל הקטגוריות'), isTrue);
    await tester.tap(find.text('מרקים'));
    await tester.pumpAndSettle();
    expect(picked, ['soup']);
    expect(_selected(tester, 'מרקים'), isTrue);
    expect(_selected(tester, 'כל הקטגוריות'), isFalse);

    // Tapping the chosen tile again changes nothing; "all categories" clears it.
    await tester.tap(find.text('מרקים'));
    await tester.tap(find.text('כל הקטגוריות'));
    await tester.pumpAndSettle();
    expect(picked, ['soup', null]);
    semantics.dispose();
  });

  testWidgets('tiles are large enough to tap', (tester) async {
    await _pump(tester);
    final tile = find.ancestor(of: find.text('מרקים'), matching: find.byType(InkWell));
    expect(tester.getSize(tile).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(tile).height, greaterThanOrEqualTo(48));
  });
}
