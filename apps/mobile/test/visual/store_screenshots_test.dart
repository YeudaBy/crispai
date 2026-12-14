// Renders the Google Play phone screenshots from the real app screens, filled with sample
// recipes and food photos. Skipped unless STORE_PHOTOS names a folder of photos (shakshuka.jpg,
// challah.jpg, challah2.jpg, hummus.jpg, tomato-sauce.jpg, berry-toast.jpg):
//   STORE_PHOTOS=/path/to/photos flutter test test/visual/store_screenshots_test.dart
// The screens land in build/store/; docs/brand/build_screenshots.py frames them for Play.
// The photos stay out of the repo (docs/play-store.md says where they came from).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/recipes/recipe_repository.dart';
import 'package:crispai/features/search/search_filters.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

final _photos = Platform.environment['STORE_PHOTOS'];

String _photo(String name) => Uri.file('$_photos/$name.jpg').toString();

const _dana = Author(id: 'u2', handle: 'dana', displayName: 'דנה לוי', defaultAvatar: 'pot');
const _yossi = Author(
  id: 'u3',
  handle: 'yossi',
  displayName: 'יוסי אברהם',
  defaultAvatar: 'rolling_pin',
);
const _michal = Author(id: 'u4', handle: 'michal', displayName: 'מיכל שגיא', defaultAvatar: 'pot');

final _cards = [
  RecipeCardData(
    id: 'challah',
    title: 'חלה מתוקה לשבת',
    author: _yossi,
    coverUrl: _photo('challah2'),
    totalMinutes: 150,
    likes: 214,
    rating: 4.9,
    difficulty: Difficulty.medium,
  ),
  RecipeCardData(
    id: 'r1',
    title: 'שקשוקה עם פטה',
    author: _dana,
    coverUrl: _photo('shakshuka'),
    totalMinutes: 35,
    likes: 128,
    rating: 4.8,
    difficulty: Difficulty.easy,
  ),
  RecipeCardData(
    id: 'hummus',
    title: 'חומוס ביתי',
    author: _michal,
    coverUrl: _photo('hummus'),
    totalMinutes: 60,
    likes: 96,
    rating: 4.7,
  ),
  RecipeCardData(
    id: 'sauce',
    title: 'רוטב עגבניות מהיר',
    author: _dana,
    coverUrl: _photo('tomato-sauce'),
    totalMinutes: 25,
    likes: 71,
    rating: 4.6,
    difficulty: Difficulty.easy,
  ),
  RecipeCardData(
    id: 'toast',
    title: 'טוסט צרפתי עם פירות יער',
    author: _michal,
    coverUrl: _photo('berry-toast'),
    totalMinutes: 20,
    likes: 58,
    rating: 4.5,
    difficulty: Difficulty.easy,
  ),
  RecipeCardData(
    id: 'braid',
    title: 'חלה קלועה בתבנית',
    author: _yossi,
    coverUrl: _photo('challah'),
    totalMinutes: 180,
    likes: 44,
    rating: 4.6,
  ),
];

final _shakshuka = RecipeDetail(
  id: 'r1',
  title: 'שקשוקה עם פטה',
  language: 'he',
  description: 'שקשוקה פיקנטית במחבת אחת, עם פטה ועשבי תיבול בסוף.',
  coverUrl: _photo('shakshuka'),
  author: _dana,
  servings: 4,
  servingsUnit: 'servings',
  totalMinutes: 35,
  prepMinutes: 10,
  cookMinutes: 25,
  difficulty: Difficulty.easy,
  likes: 128,
  saves: 342,
  commentCount: 23,
  cookedCount: 41,
  ratingAverage: 4.8,
  ratingCount: 57,
  tips: 'מי שאוהב חריף יכול להוסיף חריסה יחד עם הפפריקה.',
  ingredients: const [
    IngredientGroup(
      title: 'לרוטב',
      items: [
        Ingredient(id: 'i1', display: '3 כפות שמן זית'),
        Ingredient(id: 'i2', display: '1 בצל גדול, קצוץ'),
        Ingredient(id: 'i3', display: '1 פלפל אדום, פרוס'),
        Ingredient(id: 'i4', display: '4 שיני שום, פרוסות'),
        Ingredient(id: 'i5', display: '2 כפיות פפריקה מתוקה'),
        Ingredient(id: 'i6', display: '1 כפית כמון'),
        Ingredient(id: 'i7', display: '800 גרם עגבניות מרוסקות'),
      ],
    ),
    IngredientGroup(
      title: 'לסיום',
      items: [
        Ingredient(id: 'i8', display: '6 ביצים'),
        Ingredient(id: 'i9', display: '100 גרם פטה'),
        Ingredient(id: 'i10', display: 'חופן פטרוזיליה', optional: true),
      ],
    ),
  ],
  steps: const [
    RecipeStep(
      id: 's1',
      number: 1,
      text: 'מחממים את השמן במחבת רחבה ומטגנים את הבצל והפלפל עד שהם מתרככים.',
      timers: [TimerSpec(id: 't1', seconds: 480)],
      ingredientIds: ['i1', 'i2', 'i3'],
    ),
    RecipeStep(
      id: 's2',
      number: 2,
      text: 'מוסיפים שום, פפריקה וכמון ומערבבים דקה, עד שעולה ריח.',
      timers: [TimerSpec(id: 't2', seconds: 60)],
      ingredientIds: ['i4', 'i5', 'i6'],
    ),
    RecipeStep(
      id: 's3',
      number: 3,
      text: 'מוסיפים את העגבניות ומבשלים על אש בינונית עד שהרוטב מסמיך.',
      timers: [TimerSpec(id: 't3', seconds: 900)],
      ingredientIds: ['i7'],
    ),
    RecipeStep(
      id: 's4',
      number: 4,
      text: 'עושים גומות ברוטב, שוברים לתוכן את הביצים, מכסים ומבשלים עד שהחלבון מתייצב.',
      timers: [TimerSpec(id: 't4', seconds: 420)],
      ingredientIds: ['i8'],
    ),
    RecipeStep(
      id: 's5',
      number: 5,
      text: 'מפוררים מעל את הפטה, מפזרים פטרוזיליה ומגישים עם לחם טרי.',
      ingredientIds: ['i9', 'i10'],
    ),
  ],
);

/// Sample recipes for every list, and the shakshuka for every recipe page.
class _StoreRepository extends FakeRecipeRepository {
  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) async => Paged(switch (feed) {
    Feed.trending => _cards,
    Feed.newest => _cards.reversed.toList(),
    Feed.following => [_cards[1], _cards[3], _cards[4]],
  }, null);

  @override
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  }) async => Paged([_cards[4], _cards[3], _cards[1]], null);

  @override
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor}) async => Paged([
    PantryMatch(recipe: _cards[1], matched: const ['ביצים', 'עגבניות'], missing: 1, total: 8),
    PantryMatch(recipe: _cards[4], matched: const ['ביצים'], missing: 2, total: 6),
    PantryMatch(recipe: _cards[3], matched: const ['עגבניות'], missing: 2, total: 5),
  ], null);

  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) async => Paged(_cards, null);

  @override
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor}) async =>
      Paged([_cards[1], _cards[3]], null);

  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async => _shakshuka;
}

Future<void> _loadFonts() async {
  final heebo = FontLoader('Heebo');
  for (final weight in [400, 500, 600]) {
    heebo.addFont(rootBundle.load('assets/fonts/Heebo-$weight.ttf'));
  }
  await heebo.load();
}

final _shotKey = GlobalKey();

/// Decodes every photo before the first frame, so no screen shows a grey box.
Future<void> _precachePhotos(WidgetTester tester) async {
  final context = tester.element(find.byKey(_shotKey));
  await tester.runAsync(() async {
    for (final name in [
      'shakshuka',
      'challah',
      'challah2',
      'hummus',
      'tomato-sauce',
      'berry-toast',
    ]) {
      await precacheImage(FileImage(File('$_photos/$name.jpg')), context);
    }
  });
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  File('build/store/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!);
}

/// Opens the app signed in, at [location], and leaves the rest to [act].
Future<ProviderContainer> _open(WidgetTester tester, String location, {bool push = true}) async {
  // A 1:2 phone; saved at three device pixels per point (1080x2160).
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: fakeOverrides(_StoreRepository(), viewer: sampleViewer),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: UncontrolledProviderScope(container: container, child: const CrispApp()),
    ),
  );
  await _precachePhotos(tester);
  await _settle(tester);
  if (location != '/') {
    final router = container.read(routerProvider);
    push ? router.push(location) : router.go(location);
    await _settle(tester);
  }
  return container;
}

void main() {
  final enabled = _photos != null;
  setUpAll(() async {
    if (enabled) await _loadFonts();
  });
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
    );
  });

  testWidgets('1-home', skip: !enabled, (tester) async {
    await _open(tester, '/');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -70));
    await _settle(tester);
    await _save(tester, '1-home');
  });

  testWidgets('2-recipe', skip: !enabled, (tester) async {
    await _open(tester, '/r/r1');
    await _save(tester, '2-recipe');
  });

  testWidgets('3-ingredients', skip: !enabled, (tester) async {
    await _open(tester, '/r/r1');
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -640));
    await _settle(tester);
    await _save(tester, '3-ingredients');
  });

  testWidgets('4-cooking', skip: !enabled, (tester) async {
    await _open(tester, '/r/r1/cook');
    await tester.tap(find.text('הבא'));
    await _settle(tester);
    await tester.tap(find.text('הבא'));
    await _settle(tester);
    await tester.tap(find.text('15 דק׳'));
    // Let the timer run a little, without waiting for it to end.
    for (var i = 0; i < 107; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await _save(tester, '4-cooking');
  });

  testWidgets('5-pantry', skip: !enabled, (tester) async {
    await _open(tester, '/search', push: false);
    await tester.tap(find.text('מה יש לי'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).last, 'ביצים, עגבניות');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _settle(tester);
    await _save(tester, '5-pantry');
  });

  testWidgets('6-saved', skip: !enabled, (tester) async {
    await _open(tester, '/saved', push: false);
    await _save(tester, '6-saved');
  });
}
