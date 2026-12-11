import 'package:crispai/app/drawing.dart';
import 'package:crispai/app/empty_state.dart';
import 'package:crispai/app/theme.dart';
import 'package:crispai/app/user_avatar.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: buildTheme(Brightness.light),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: child),
  ),
);

void main() {
  test('every API avatar has a drawing, under the same snake_case key', () {
    for (final a in api.DefaultAvatar.values) {
      expect(kitchenAvatars[avatarKey(a)], isNotNull, reason: a.name);
    }
    expect(avatarKey(api.DefaultAvatar.rollingPin), 'rolling_pin');
    expect(kitchenAvatars.length, api.DefaultAvatar.values.length);
  });

  test('a drawing becomes an SVG with its ink and accent colors', () {
    final svg = kitchenAvatars['whisk']!.svg(
      ink: const Color(0xFF111111),
      accent: const Color(0xFFCC5500),
      stroke: 2,
    );
    expect(svg, startsWith('<svg'));
    expect(svg, contains('#111111'));
    expect(svg, contains('#cc5500'));
    expect(svg, contains('stroke-width="2'));
  });

  testWidgets('with no photo, the avatar draws the kitchen drawing', (tester) async {
    await tester.pumpWidget(_wrap(const UserAvatar(name: 'נועה', defaultAvatar: 'egg')));
    expect(find.byType(DrawingView), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.text('נ'), findsNothing);
  });

  testWidgets('an empty state shows its drawing, words and action', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          art: EmptyArt.saved,
          title: 'הספר עוד ריק',
          body: 'שמרו מתכון והוא יחכה כאן.',
          action: TextButton(onPressed: () => tapped = true, child: const Text('לחיפוש')),
        ),
      ),
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.text('הספר עוד ריק'), findsOneWidget);
    expect(find.text('שמרו מתכון והוא יחכה כאן.'), findsOneWidget);
    await tester.tap(find.text('לחיפוש'));
    expect(tapped, isTrue);
  });
}
