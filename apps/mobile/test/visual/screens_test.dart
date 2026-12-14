// Renders the main screens to PNG files for a visual review, in light and dark, with the real
// Heebo font. Skipped unless SCREENSHOTS=1:
//   SCREENSHOTS=1 flutter test test/visual/screens_test.dart
// The files land in build/screens/.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/app/toasts.dart';
import 'package:crispai/features/activity/activity_repository.dart';
import 'package:crispai/features/recipes/domain.dart' show Author, RecipeDetail;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const screens = {
  'home': '/',
  'search': '/search',
  'saved': '/saved',
  'profile': '/profile',
  'settings': '/settings',
  'welcome': '/welcome',
  'edit-profile': '/settings/profile',
  'recipe': '/r/r1',
  'cook': '/r/r1/cook',
  'comments': '/r/r1/comments',
  'user': '/u/dana',
  'drafts': '/drafts',
  'notifications': '/notifications',
  'shopping': '/shopping',
  'login': '/login',
  'register': '/register',
  'forgot': '/forgot-password',
  'collections': '/saved?view=collections',
  'collection': '/collections/c1',
};

Future<void> _loadFonts() async {
  final heebo = FontLoader('Heebo');
  for (final weight in [400, 500, 600]) {
    heebo.addFont(rootBundle.load('assets/fonts/Heebo-$weight.ttf'));
  }
  await heebo.load();
}

Future<void> _save(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final file = File('build/screens/$name.png')..createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}

final _shotKey = GlobalKey();

/// Decodes the chat photos into the image cache before the screen builds. A photo that
/// starts loading inside the test's fake clock never finishes.
Future<void> _loadChatPhotos() async {
  final photos = Platform.environment['SCREEN_PHOTOS'];
  if (photos == null) return;
  for (final name in ['challah', 'shakshuka', 'banana']) {
    final done = Completer<void>();
    final stream = FileImage(File.fromUri(Uri.parse('file://$photos/$name.jpg')))
        .resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (_, _) => done.complete(),
      onError: (e, _) => done.completeError(e),
    );
    stream.addListener(listener);
    await done.future;
    // Keep a listener, or the cache drops the decoded photo.
  }
}

/// A lively "what's cooking" chat for the screenshots. SCREEN_PHOTOS names a folder with
/// challah.jpg, shakshuka.jpg and banana.jpg; without it the photos stay blank.
FakeActivityRepository _chat() {
  final photos = Platform.environment['SCREEN_PHOTOS'];
  String? photo(String name) => photos == null ? null : 'file://$photos/$name.jpg';
  const dana = Author(id: 'u-dana', handle: 'dana', displayName: 'דנה לוי', defaultAvatar: 'bread');
  const yossi = Author(
    id: 'u-yossi',
    handle: 'yossi',
    displayName: 'יוסי אברהם',
    defaultAvatar: 'pan',
  );
  const maya = Author(id: 'u-maya2', handle: 'maya', displayName: 'מאיה', defaultAvatar: 'cupcake');
  final me = Author(id: sampleViewer.id, handle: sampleViewer.handle, displayName: 'נועה כהן');
  final challah = ActivityRecipe(
    id: 'r1',
    title: 'חלה מתוקה',
    language: 'he',
    author: yossi,
    coverUrl: photo('challah'),
  );
  final shakshuka = ActivityRecipe(
    id: 'r1',
    title: 'שקשוקה עם פטה',
    language: 'he',
    author: yossi,
    coverUrl: photo('shakshuka'),
  );
  final banana = ActivityRecipe(
    id: 'r1',
    title: 'Banana Bread',
    language: 'en',
    author: dana,
    coverUrl: photo('banana'),
  );
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 9);
  final yesterday = today.subtract(const Duration(days: 1));
  ActivityItem item(
    String id,
    ActivityKind kind,
    Author? actor,
    ActivityRecipe recipe,
    DateTime at, {
    String? text,
    String? photoUrl,
  }) => ActivityItem(
    id: id,
    kind: kind,
    actor: actor,
    recipe: recipe,
    createdAt: at,
    text: text,
    photoUrl: photoUrl,
  );
  final items = [
    item(
      'c6',
      ActivityKind.commented,
      maya,
      shakshuka,
      today.add(const Duration(hours: 2, minutes: 41)),
      text: 'כמה זמן היא צריכה על האש עד שהביצים מוכנות?',
    ),
    item(
      'c5',
      ActivityKind.cooked,
      me,
      shakshuka,
      today.add(const Duration(hours: 2, minutes: 12)),
      text: 'הכנתי לארוחת בוקר, כולם ביקשו עוד',
    ),
    item('c4', ActivityKind.published, yossi, shakshuka, today.add(const Duration(minutes: 18))),
    item(
      'c3',
      ActivityKind.cooked,
      null,
      banana,
      yesterday.add(const Duration(hours: 11)),
      text: 'נגמרה תוך שעה',
    ),
    item(
      'c2',
      ActivityKind.commented,
      dana,
      challah,
      yesterday.add(const Duration(hours: 8, minutes: 6)),
      text: 'מישהו ניסה עם קמח כוסמין?',
    ),
    item(
      'c1',
      ActivityKind.cooked,
      dana,
      challah,
      yesterday.add(const Duration(hours: 8, minutes: 2)),
      text: 'יצאה רכה בטירוף. שמתי קצת יותר דבש',
      photoUrl: photo('challah'),
    ),
  ];
  return FakeActivityRepository(
    items: {ActivityScope.following: items, ActivityScope.everyone: items},
  );
}

void main() {
  final enabled = Platform.environment['SCREENSHOTS'] == '1';
  setUpAll(() async {
    if (enabled) await _loadFonts();
  });
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
    );
  });

  for (final brightness in Brightness.values) {
    for (final signedIn in [true, false]) {
      for (final MapEntry(key: name, value: location) in screens.entries) {
        const signedOutOnly = {'login', 'register', 'forgot'};
        if (!signedIn && !{...signedOutOnly, 'profile', 'settings'}.contains(name)) continue;
        if (signedIn && signedOutOnly.contains(name)) continue;
        final label = '${brightness.name}-${signedIn ? '' : 'out-'}$name';
        testWidgets(label, skip: !enabled, (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
          addTearDown(tester.view.reset);
          final container = ProviderContainer(
            overrides: fakeOverrides(
              FakeRecipeRepository(),
              viewer: signedIn ? sampleViewer : null,
              inbox: FakeNotificationsRepository(items: sampleInbox()),
              shopping: FakeShoppingRepository(items: sampleShopping()),
              mine: FakeMyRecipesRepository(items: sampleMyRecipes()),
              collections: FakeCollectionsRepository(
                collections: [
                  sampleCollection(itemCount: 3),
                  sampleCollection(id: 'c2', name: 'אפייה של חג', isPublic: true, itemCount: 12),
                  sampleCollection(id: 'c3', name: 'מרקים לחורף'),
                  sampleCollection(
                    id: 'd1',
                    name: 'מאפים של שישי',
                    isPublic: true,
                    itemCount: 7,
                    ownerId: 'u2',
                  ),
                ],
                recipes: {'c1': FakeRecipeRepository().sampleCards},
              ),
            ),
          );
          addTearDown(container.dispose);
          await tester.pumpWidget(
            RepaintBoundary(
              key: _shotKey,
              child: UncontrolledProviderScope(container: container, child: const CrispApp()),
            ),
          );
          await tester.pumpAndSettle();
          if (location != '/') {
            container.read(routerProvider).go(location);
            await tester.pumpAndSettle();
          }
          // SVG icons decode asynchronously.
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
          await tester.pumpAndSettle();
          await _save(tester, label);
        });
      }
    }
    for (final (name, location) in [
      ('chat', '/activity'),
      ('chat-info', '/activity/info'),
      ('home-chat', '/'),
    ]) {
      testWidgets('${brightness.name}-$name', skip: !enabled, (tester) async {
        // The chat shot is tall, to show a good stretch of the conversation.
        tester.view.physicalSize = Size(390, switch (location) {
          '/' => 844,
          '/activity' => 1500,
          _ => 1250,
        });
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(tester.view.reset);
        final container = ProviderContainer(
          overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer, activity: _chat()),
        );
        addTearDown(container.dispose);
        await tester.runAsync(_loadChatPhotos);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _shotKey,
            child: UncontrolledProviderScope(container: container, child: const CrispApp()),
          ),
        );
        await tester.pumpAndSettle();
        if (location == '/') {
          final open = find.text('לכל השיחה');
          await tester.scrollUntilVisible(open, 300, scrollable: find.byType(Scrollable).first);
          await Scrollable.ensureVisible(tester.element(open), alignment: 0.85);
        } else {
          container.read(routerProvider).go(location);
        }
        await tester.pumpAndSettle();
        // SVG icons decode asynchronously.
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
        await _save(tester, '${brightness.name}-$name');
      });
    }
    testWidgets('${brightness.name}-home-scrolled', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      // Down to the recipe of the week.
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-home-scrolled');
    });
    testWidgets('${brightness.name}-recipe-steps', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).push('/r/r1');
      await tester.pumpAndSettle();
      await tester.tap(find.text('שלבים · 2'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-recipe-steps');
    });
    // The recipe with its photo behind it, at the top, part way up and with the photo gone.
    // SCREEN_PHOTOS names a folder with shakshuka.jpg; without it the photo stays blank.
    for (final (stage, offset) in [('top', 0.0), ('mid', 170.0), ('end', 700.0)]) {
      testWidgets('${brightness.name}-recipe-photo-$stage', skip: !enabled, (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(tester.view.reset);
        final photos = Platform.environment['SCREEN_PHOTOS'];
        final repo = FakeRecipeRepository()
          ..detail = RecipeDetail.fromJson({
            ...sampleRecipe.toJson(),
            'title': 'שקשוקה עם פטה',
            'description': 'עגבניות, פלפלים וביצים רכות במחבת אחת, עם פטה מפוררת מעל.',
            'cover_url': photos == null
                ? 'https://cdn.example/r1.webp'
                : 'file://$photos/shakshuka.jpg',
            'total_minutes': 50,
            'rating_average': 4.3,
            'rating_count': 3,
            'comment_count': 4,
            'cooked_count': 2,
            'forks': 2,
            'likes': 12,
            'saves': 5,
            'categories': [
              {'slug': 'breakfast', 'name': 'ארוחת בוקר'},
            ],
            'cuisine': {'slug': 'israeli', 'name': 'ישראלי'},
          });
        final container = ProviderContainer(overrides: fakeOverrides(repo, viewer: sampleViewer));
        addTearDown(container.dispose);
        await tester.runAsync(_loadChatPhotos);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _shotKey,
            child: UncontrolledProviderScope(container: container, child: const CrispApp()),
          ),
        );
        await tester.pumpAndSettle();
        container.read(routerProvider).push('/r/r1');
        await tester.pumpAndSettle();
        if (offset > 0) {
          final scrollable = find
              .descendant(of: find.byType(CustomScrollView).last, matching: find.byType(Scrollable))
              .first;
          tester.state<ScrollableState>(scrollable).position.jumpTo(offset);
          await tester.pumpAndSettle();
        }
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
        await _save(tester, '${brightness.name}-recipe-photo-$stage');
      });
    }
    testWidgets('${brightness.name}-toast', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go('/register');
      await tester.pumpAndSettle();
      AppToaster.of(tester.element(find.byType(Scaffold).last))
          .error('ההתחברות עם Google לא הושלמה. אפשר לנסות שוב או להיכנס עם אימייל.');
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-toast');
    });
    testWidgets('${brightness.name}-filters', skip: !enabled, (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: fakeOverrides(FakeRecipeRepository()));
      addTearDown(container.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: UncontrolledProviderScope(container: container, child: const CrispApp()),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go('/search');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('סינון'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('טבעוני'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      await _save(tester, '${brightness.name}-filters');
    });
  }
}
