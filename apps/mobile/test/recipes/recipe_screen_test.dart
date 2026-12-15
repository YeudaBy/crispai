import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/recipes/step_media.dart';
import 'package:crispai/features/search/search_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  FakeRecipeRepository? repo,
  Viewer? viewer = const Viewer(
    id: 'u9',
    handle: 'guest',
    displayName: 'אורח',
    emailVerified: true,
  ),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(repo ?? FakeRecipeRepository(), viewer: viewer),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push('/r/r1');
  await tester.pumpAndSettle();
  return container;
}

RecipeDetail _withTaxonomy() => RecipeDetail.fromJson({
  ...sampleRecipe.toJson(),
  'categories': [
    {'slug': 'soup', 'name': 'מרקים'},
  ],
  'cuisine': {'slug': 'italian', 'name': 'איטלקי'},
});

void main() {
  testWidgets('the facts card shows the total, difficulty and servings, and splits the time', (
    tester,
  ) async {
    await _pump(tester);
    for (final label in ['זמן כולל: 35 דק׳', 'קושי: קל', 'מנות: 4']) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.bySemanticsLabel('חלוקת הזמן: הכנה 10 דק׳, בישול/אפייה 25 דק׳'), findsOneWidget);
  });

  testWidgets('time the author left over is shown as waiting', (tester) async {
    final repo = FakeRecipeRepository()
      ..detail = RecipeDetail.fromJson({...sampleRecipe.toJson(), 'total_minutes': 95});
    await _pump(tester, repo: repo);
    expect(
      find.bySemanticsLabel('חלוקת הזמן: הכנה 10 דק׳, המתנה שעה, בישול/אפייה 25 דק׳'),
      findsOneWidget,
    );
  });

  testWidgets('the photo stays behind the recipe and fades as it scrolls up', (tester) async {
    final repo = FakeRecipeRepository()
      ..detail = RecipeDetail.fromJson({
        ...sampleRecipe.toJson(),
        'cover_url': 'https://cdn.example/r1.webp',
      });
    await _pump(tester, repo: repo);
    // No bar over the photo: light status-bar icons, a round back button.
    expect(find.byType(AppBar), findsNothing);
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
    );
    expect(region.value, SystemUiOverlayStyle.light);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byTooltip('עוד פעולות'), findsOneWidget);

    double photoOpacity() => tester
        .widget<Opacity>(
          find.ancestor(of: find.bySemanticsLabel('שקשוקה'), matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(photoOpacity(), 1);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(photoOpacity(), inExclusiveRange(0, 1));
  });

  testWidgets('a reader saves from the save tile', (tester) async {
    final repo = FakeRecipeRepository();
    await _pump(tester, repo: repo);
    await tester.tap(find.bySemanticsLabel('שמירה'));
    await tester.pumpAndSettle();
    expect(repo.savedCalls, [('r1', true)]);
    expect(find.bySemanticsLabel('נשמר'), findsOneWidget);
  });

  testWidgets('checking ingredients counts them, and the count clears', (tester) async {
    await _pump(tester);
    expect(find.text('0 מתוך 2 מוכנים'), findsOneWidget);
    // The reactions row sits above the ingredients, so bring the line into view first.
    await tester.ensureVisible(find.text('6 ביצים'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 ביצים'));
    await tester.pumpAndSettle();
    expect(find.text('1 מתוך 2 מוכנים'), findsOneWidget);
    await tester.ensureVisible(find.text('ניקוי סימונים'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ניקוי סימונים'));
    await tester.pumpAndSettle();
    expect(find.text('0 מתוך 2 מוכנים'), findsOneWidget);
  });

  testWidgets('the steps tab shows the steps and the tip', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('שלבים · 2'));
    await tester.pumpAndSettle();
    expect(find.text('שוברים פנימה את הביצים.'), findsOneWidget);
    await tester.ensureVisible(find.text('אפשר להוסיף פטה בסוף.'));
    expect(find.text('טיפים'), findsOneWidget);
  });

  testWidgets('a step shows its own time', (tester) async {
    final json = sampleRecipe.toJson();
    final steps = [...(json['steps']! as List).cast<Map<String, Object?>>()];
    steps[1] = {...steps[1], 'minutes': 90, 'time_kind': 'rest'};
    final repo = FakeRecipeRepository()..detail = RecipeDetail.fromJson({...json, 'steps': steps});
    await _pump(tester, repo: repo);
    await tester.tap(find.text('שלבים · 2'));
    await tester.pumpAndSettle();
    expect(find.text('המתנה: שעה ו־30 דק׳'), findsOneWidget);
  });

  testWidgets('the menu copies the recipe link', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester);
    await tester.tap(find.byTooltip('עוד פעולות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('העתקת קישור'));
    await tester.pumpAndSettle();
    expect(copied, endsWith('/r/r1'));
    expect(find.text('הקישור הועתק'), findsOneWidget);
  });

  testWidgets('a step shows its video as a poster with a labelled play button', (tester) async {
    final json = sampleRecipe.toJson();
    final steps = [
      for (final step in json['steps']! as List) Map<String, Object?>.from(step as Map),
    ];
    steps[1]['media'] = const StepMedia(
      imageUrl: 'https://cdn.example/s2.webp',
      videoUrl: 'https://cdn.example/s2.mp4',
      durationMs: 24000,
      width: 720,
      height: 1280,
    ).toJson();
    final repo = FakeRecipeRepository()..detail = RecipeDetail.fromJson({...json, 'steps': steps});
    await _pump(tester, repo: repo);
    await tester.tap(find.text('שלבים · 2'));
    await tester.pumpAndSettle();

    final play = find.bySemanticsLabel('הפעלת הסרטון של שלב 2');
    await tester.ensureVisible(play);
    expect(play, findsOneWidget);
    expect(find.text('סרטון · 0:24'), findsOneWidget);
    expect(find.byType(StepMediaView), findsOneWidget);
  });

  testWidgets('category and cuisine pills open search with that filter', (tester) async {
    final repo = FakeRecipeRepository()..detail = _withTaxonomy();
    await _pump(tester, repo: repo);
    expect(find.bySemanticsLabel('קטגוריות של המתכון'), findsOneWidget);
    expect(find.text('מרקים'), findsOneWidget);

    await tester.tap(find.text('איטלקי'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('איטלקי'), findsOneWidget);
  });

  test('categories and cuisine survive the offline copy', () {
    final detail = _withTaxonomy();
    final back = RecipeDetail.fromJson(detail.toJson());
    expect(back.categories.single.value, 'soup');
    expect(back.categories.single.label, 'מרקים');
    expect(back.cuisine?.label, 'איטלקי');
    expect(RecipeDetail.fromJson(sampleRecipe.toJson()).cuisine, isNull);
  });
}
