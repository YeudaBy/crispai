import 'package:crispai/features/social/reaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import 'social_test.dart' show pumpAt;

void main() {
  group('Reactions.withMine', () {
    const start = Reactions(
      counts: [(emoji: Reaction.yum, count: 2), (emoji: Reaction.heart, count: 1)],
      mine: Reaction.heart,
    );

    test('switching moves your count to the new emoji and drops an empty one', () {
      final next = start.withMine(Reaction.yum);
      expect(next.mine, Reaction.yum);
      expect(next.counts, [(emoji: Reaction.yum, count: 3)]);
    });

    test('taking yours back lowers its count', () {
      final next = start.withMine(null);
      expect(next.mine, isNull);
      expect(next.counts, [(emoji: Reaction.yum, count: 2)]);
    });
  });

  testWidgets('reacting to a comment from the picker, then taking it back', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);

    await tester.tap(find.byTooltip('להגיב באימוג׳י').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('טעים'));
    await tester.pumpAndSettle();
    expect(social.reactions.single, (ReactionTarget.comment, 'c1', Reaction.yum));

    // The chip shows the new count, pressed; tapping it takes the reaction back.
    final chip = find.bySemanticsLabel('טעים: 1');
    expect(chip, findsOneWidget);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(social.reactions.last, (ReactionTarget.comment, 'c1', null));
    expect(find.bySemanticsLabel('טעים: 1'), findsNothing);
  });

  testWidgets('a signed-out visitor is sent to sign in', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social, viewer: null);

    await tester.tap(find.byTooltip('להגיב באימוג׳י').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('לב'));
    await tester.pumpAndSettle();
    expect(social.reactions, isEmpty);
    expect(find.text('ברוכים השבים'), findsOneWidget);
  });

  testWidgets('the recipe\'s reactions sit in the row with comments and "made it"', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1', social: social);

    final pill = find.bySemanticsLabel('להגיב באימוג׳י');
    expect(pill, findsOneWidget);
    // One row: the pill is level with the comments button, not on a line of its own.
    final comments = find.bySemanticsLabel(RegExp(r'^תגובות'));
    expect(tester.getCenter(pill).dy, closeTo(tester.getCenter(comments.first).dy, 1));

    await tester.tap(pill);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('טעים'));
    await tester.pumpAndSettle();
    expect(social.reactions.single, (ReactionTarget.recipe, 'r1', Reaction.yum));
    expect(find.bySemanticsLabel('תגובה אחת באימוג׳י, להגיב'), findsOneWidget);

    // The choices show their counts.
    await tester.tap(find.bySemanticsLabel('תגובה אחת באימוג׳י, להגיב'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('טעים: 1'), findsOneWidget);
  });
}
