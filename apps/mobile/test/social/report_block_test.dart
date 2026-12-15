import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/social/social_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';
import 'social_test.dart' show pumpAt;

void main() {
  testWidgets('reporting a recipe sends the reason and the details', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(
      tester,
      '/r/r1',
      social: social,
      viewer: const Viewer(id: 'u9', handle: 'guest', displayName: 'אורח', emailVerified: true),
    );
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('דיווח על המתכון'));
    await tester.pumpAndSettle();

    // Nothing can be sent until a reason is picked.
    final submit = find.widgetWithText(ShadButton, 'שליחת דיווח');
    expect(tester.widget<ShadButton>(submit).onPressed, isNull);
    await tester.tap(find.text('ספאם'));
    await tester.enterText(find.byType(TextField), '  same link in every recipe ');
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(social.reports.single, (
      ReportTarget.recipe,
      'r1',
      ReportReason.spam,
      '  same link in every recipe ',
    ));
    expect(find.text('תודה, הדיווח התקבל ויטופל.'), findsOneWidget);
  });

  testWidgets('no report entry on your own recipe', (tester) async {
    await pumpAt(tester, '/r/r1', repo: _OwnRecipeRepository());
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    expect(find.text('העתקת קישור'), findsOneWidget);
    expect(find.text('דיווח על המתכון'), findsNothing);
  });

  testWidgets('a comment by someone else can be reported, your own cannot', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);
    // Dana's comment has a flag; the reply by the viewer (the recipe author) does not.
    expect(find.byTooltip('דיווח'), findsOneWidget);
    await tester.tap(find.byTooltip('דיווח'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('פוגעני'));
    await tester.pump();
    await tester.tap(find.text('שליחת דיווח'));
    await tester.pumpAndSettle();
    expect(social.reports.single, (ReportTarget.comment, 'c1', ReportReason.abuse, ''));
    expect(social.urgentReports.single, isFalse);
  });

  testWidgets('a report can be marked urgent', (tester) async {
    final social = FakeSocialRepository();
    await pumpAt(tester, '/r/r1/comments', social: social);
    await tester.tap(find.byTooltip('דיווח'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מסוכן'));
    await tester.tap(find.text('דחוף: מישהו עלול להיפגע'));
    await tester.pump();
    await tester.tap(find.text('שליחת דיווח'));
    await tester.pumpAndSettle();
    expect(social.reports.single.$3, ReportReason.dangerous);
    expect(social.urgentReports.single, isTrue);
  });

  testWidgets('blocking someone asks first, then hides the follow button', (tester) async {
    final social = FakeSocialRepository()..follows.add('u2');
    await pumpAt(tester, '/u/dana', social: social);
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('חסימה'));
    await tester.pumpAndSettle();
    expect(find.textContaining('לחסום את המשתמש?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ShadButton, 'חסימה'));
    await tester.pumpAndSettle();

    expect(social.blocks, {'u2'});
    expect(find.text('במעקב'), findsNothing);
    expect(find.text('המשתמש חסום. אפשר לבטל את החסימה מהתפריט.'), findsOneWidget);

    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ביטול חסימה'));
    await tester.pumpAndSettle();
    expect(social.blocks, isEmpty);
    expect(find.text('מעקב'), findsOneWidget);
  });

  testWidgets('no report or block on your own profile, only sharing', (tester) async {
    await pumpAt(
      tester,
      '/u/dana',
      viewer: const Viewer(id: 'u2', handle: 'dana', displayName: 'דנה', emailVerified: true),
    );
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    expect(find.text('שיתוף הפרופיל'), findsOneWidget);
    expect(find.text('דיווח על המשתמש'), findsNothing);
    expect(find.text('חסימה'), findsNothing);
  });
}

class _OwnRecipeRepository extends FakeRecipeRepository {
  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async =>
      RecipeDetail.fromJson({...sampleRecipe.toJson(), 'can_edit': true});
}
