import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';

import 'dart:typed_data';

import 'package:crispai/core/local_db.dart';
import 'package:crispai/core/media_upload.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/editor/draft_store.dart';
import 'package:crispai/features/editor/ingredient_links_editor.dart';
import 'package:crispai/features/editor/step_media_editor.dart';
import 'package:crispai/features/profile/photo_cropper.dart';
import 'package:crispai/features/profile/profile_photos.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';
import 'fake_remote.dart';

Finder field(String label) => find.widgetWithText(TextField, label);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LocalDatabase db;
  late FakeRecipeRemote remote;
  late ProviderContainer container;

  Future<void> pumpDrafts(WidgetTester tester, {List<Override> extra = const []}) async {
    // Tall enough that the lazily built form holds every field below the recipe photo.
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = LocalDatabase(NativeDatabase.memory());
    remote = FakeRecipeRemote();
    container = ProviderContainer(
      overrides: [
        ...fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer, db: db, remote: remote),
        ...extra,
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).push('/drafts');
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    // Let the sync queue's debounce fire, then unmount. The in-memory database is dropped with
    // the container (closing it waits on work the fake test clock never runs).
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    // Drift closes cancelled stream queries on a zero-delay timer.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('a new recipe is saved on the device, synced and published', (tester) async {
    await pumpDrafts(tester);
    expect(find.text('אין כאן מתכונים עדיין'), findsOneWidget);

    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    remote.offline = true;
    await tester.enterText(field('שם המתכון'), 'שקשוקה');
    await tester.enterText(field('מצרכים'), '2 כפות שמן זית\n6 ביצים');
    await tester.enterText(field('אופן ההכנה'), 'מבשלים 10 דקות.');
    await tester.pump(const Duration(milliseconds: 500)); // editor pause → device
    await tester.pump(const Duration(seconds: 2)); // sync debounce → offline
    await tester.pump();

    final drafts = await container.read(draftStoreProvider).list(sampleViewer.id);
    expect(drafts.single.form.title, 'שקשוקה');
    expect(find.text('נשמר במכשיר, ממתין לשליחה'), findsOneWidget);
    expect(remote.calls, isEmpty);

    remote.offline = false;
    await tester.tap(find.text('פרסום'));
    await tester.pumpAndSettle();
    expect(remote.calls, ['create', 'publish r1@1']);
    // The published recipe replaces the editor.
    expect(find.text('מתחילים להכין'), findsOneWidget);
    expect(await container.read(draftStoreProvider).list(sampleViewer.id), isEmpty);
    await finish(tester);
  });

  testWidgets('recipe fields follow the recipe language, not the UI', (tester) async {
    await pumpDrafts(tester);
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field('שם המתכון')).textDirection, TextDirection.rtl);
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(tester.widget<TextField>(field('שם המתכון')).textDirection, TextDirection.ltr);
    // Numbers are not recipe text: they keep the UI direction.
    expect(tester.widget<TextField>(field('כמות')).textDirection, isNull);
    await finish(tester);
  });

  testWidgets('deleting asks first and removes the draft', (tester) async {
    await pumpDrafts(tester);
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('מחיקת הטיוטה'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();
    expect(find.text('אין כאן מתכונים עדיין'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a recipe photo is framed at 4:3, uploaded and kept in the draft', (tester) async {
    final shapes = <CropShape>[];
    final uploader = _Uploader();
    await pumpDrafts(
      tester,
      extra: [
        photoChooserProvider.overrideWithValue((context, shape, title) async {
          shapes.add(shape);
          return Uint8List.fromList([1, 2, 3]);
        }),
        mediaUploaderProvider.overrideWithValue(uploader),
      ],
    );
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('הוספת תמונה'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('הוספת תמונה'));
    await tester.pumpAndSettle();
    expect(shapes, [CropShape.photo]);
    expect(uploader.uploads, [3]);
    expect(find.text('החלפת התמונה'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500)); // editor pause → device
    var draft = (await container.read(draftStoreProvider).list(sampleViewer.id)).single;
    expect(draft.form.coverMediaId, 'c1');

    await tester.tap(find.text('הסרת התמונה'));
    await tester.pump(const Duration(milliseconds: 500));
    draft = (await container.read(draftStoreProvider).list(sampleViewer.id)).single;
    expect(draft.form.coverMediaId, '');
    expect(find.text('הוספת תמונה'), findsOneWidget);
    await finish(tester);
  });
  testWidgets('each ingredient line can be linked to a catalog ingredient, or to none', (
    tester,
  ) async {
    final searched = <String>[];
    await pumpDrafts(
      tester,
      extra: [
        ingredientSearchProvider.overrideWithValue((query) async {
          searched.add(query);
          return const [
            DraftIngredientLink(id: 'cat-flour', name: 'קמח'),
            DraftIngredientLink(id: 'cat-bread-flour', name: 'קמח לחם'),
          ];
        }),
      ],
    );
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('רכיבים מהרשימה'));
    expect(find.textContaining('כשהמצרכים כתובים'), findsOneWidget);

    await tester.enterText(field('מצרכים'), 'לבצק:\n2 כוסות קמח\nמים');
    await tester.pump();
    expect(find.text('הרכיב ייבחר בשמירה'), findsNWidgets(2));

    await tester.ensureVisible(find.text('2 כוסות קמח').last);
    await tester.tap(find.text('2 כוסות קמח').last);
    await tester.pumpAndSettle();
    expect(find.text('איזה רכיב זה?'), findsOneWidget);
    expect(searched, ['2 כוסות קמח']); // the fake parser keeps the whole line as the name
    await tester.tap(find.text('קמח לחם'));
    await tester.pumpAndSettle();
    expect(find.text('קמח לחם'), findsOneWidget);

    await tester.tap(find.text('מים').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('בלי רכיב מהרשימה').last);
    await tester.pumpAndSettle();

    await tester.pump(const Duration(milliseconds: 500)); // editor pause → device
    final draft = (await container.read(draftStoreProvider).list(sampleViewer.id)).single;
    expect(draft.form.ingredientLinks['2 כוסות קמח']?.id, 'cat-bread-flour');
    expect(draft.form.ingredientLinks.containsKey('מים'), isTrue);
    expect(draft.form.ingredientLinks['מים'], isNull);

    await tester.pump(const Duration(seconds: 2)); // sync debounce → server
    await tester.pump();
    final items = [
      for (final s in remote.bodies.last['ingredient_sections']! as List)
        for (final i in (s as Map)['items'] as List) i as Map,
    ];
    expect(
      [for (final i in items) (i['raw_text'], i['ingredient_id'], i['unlinked'])],
      [('2 כוסות קמח', 'cat-bread-flour', false), ('מים', null, true)],
    );
    await finish(tester);
  });

  testWidgets('an ingredient missing from the catalog can be added, and waits for approval', (
    tester,
  ) async {
    final added = <String>[];
    await pumpDrafts(
      tester,
      extra: [
        ingredientSearchProvider.overrideWithValue(
          (query) async => const [DraftIngredientLink(id: 'cat-thyme', name: 'זעתר')],
        ),
        ingredientAddProvider.overrideWithValue((name) async {
          added.add(name);
          return DraftIngredientLink(id: 'mine-1', name: name, pending: true);
        }),
      ],
    );
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.enterText(field('מצרכים'), 'זעתר טרי');
    await tester.pump();
    await tester.ensureVisible(find.text('זעתר טרי').last);
    await tester.tap(find.text('זעתר טרי').last);
    await tester.pumpAndSettle();

    expect(find.text('להוסיף את „זעתר טרי” כרכיב חדש'), findsOneWidget);
    await tester.tap(find.text('להוסיף את „זעתר טרי” כרכיב חדש'));
    await tester.pumpAndSettle();
    expect(added, ['זעתר טרי']);
    expect(find.text('זעתר טרי · ממתין לאישור'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500)); // editor pause → device
    final draft = (await container.read(draftStoreProvider).list(sampleViewer.id)).single;
    final link = draft.form.ingredientLinks['זעתר טרי'];
    expect(link?.id, 'mine-1');
    expect(link?.pending, isTrue);
    await tester.pump(const Duration(seconds: 2)); // sync debounce → server
    await tester.pump();
    await finish(tester);
  });

  testWidgets('the add tile is not offered when a catalog item has this exact name', (
    tester,
  ) async {
    await pumpDrafts(
      tester,
      extra: [
        ingredientSearchProvider.overrideWithValue(
          (query) async => const [DraftIngredientLink(id: 'cat-water', name: 'מים')],
        ),
      ],
    );
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.enterText(field('מצרכים'), 'מים');
    await tester.pump();
    await tester.ensureVisible(find.text('מים').last);
    await tester.tap(find.text('מים').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('כרכיב חדש'), findsNothing);
    await tester.tap(find.text('מים').last);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await finish(tester);
  });

  testWidgets('each step can get a photo or a short video, which follows the step', (tester) async {
    final uploader = _Uploader();
    final types = <String>[];
    var videoSize = 2000;
    await pumpDrafts(
      tester,
      extra: [
        photoChooserProvider.overrideWithValue(
          (context, shape, title) async => Uint8List.fromList([1, 2, 3]),
        ),
        stepVideoChooserProvider.overrideWithValue(
          () async => PickedVideo(
            open: () => Stream.value([0, 0]),
            size: videoSize,
            contentType: 'video/mp4',
          ),
        ),
        mediaUploaderProvider.overrideWithValue(_TypedUploader(uploader, types)),
      ],
    );
    await tester.tap(find.text('מתכון חדש'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('תמונות וסרטונים לשלבים'));
    expect(find.textContaining('כשהשלבים כתובים'), findsOneWidget);

    await tester.enterText(field('אופן ההכנה'), '1. משמנים תבנית.\n2. מקפלים את הבצק.');
    await tester.pump();
    expect(find.text('שלב 1'), findsOneWidget);
    expect(find.text('מקפלים את הבצק.'), findsOneWidget);

    await tester.tap(find.byTooltip('הוספת תמונה לשלב 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('הוספת סרטון לשלב 2'));
    await tester.pumpAndSettle();
    expect(types, ['image/png', 'video/mp4']);
    expect(find.text('0:24'), findsOneWidget);
    expect(find.byTooltip('הסרת התמונה או הסרטון משלב 1'), findsOneWidget);

    // Rewording a step keeps its video on it.
    await tester.enterText(field('אופן ההכנה'), '1. משמנים תבנית.\n2. מקפלים את הבצק פעמיים.');
    await tester.pump(const Duration(milliseconds: 500)); // editor pause → device
    var draft = (await container.read(draftStoreProvider).list(sampleViewer.id)).single;
    expect(draft.form.stepMedia.keys, ['משמנים תבנית.', 'מקפלים את הבצק פעמיים.']);
    expect(draft.form.stepMedia['מקפלים את הבצק פעמיים.']?.isVideo, isTrue);

    await tester.tap(find.byTooltip('הסרת התמונה או הסרטון משלב 1'));
    await tester.pump(const Duration(milliseconds: 500));
    draft = (await container.read(draftStoreProvider).list(sampleViewer.id)).single;
    expect(draft.form.stepMedia.containsKey('משמנים תבנית.'), isTrue);
    expect(draft.form.stepMedia['משמנים תבנית.'], isNull);

    // A video over the limit never starts uploading, and the cook hears why.
    videoSize = 200 * 1024 * 1024;
    await tester.tap(find.byTooltip('הוספת סרטון לשלב 1'));
    await tester.pumpAndSettle();
    expect(types, hasLength(2));
    expect(find.textContaining('הסרטון גדול מדי'), findsOneWidget);
    await finish(tester);
  });
}

/// Records the type of each step upload, then lets [_Uploader] answer.
class _TypedUploader implements MediaUploader {
  _TypedUploader(this.inner, this.types);
  final _Uploader inner;
  final List<String> types;

  @override
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType}) =>
      inner.uploadImage(bytes, contentType: contentType);

  @override
  Future<UploadedMedia> uploadStepMedia(
    Stream<List<int>> bytes, {
    required int size,
    required String contentType,
  }) {
    types.add(contentType);
    return inner.uploadStepMedia(bytes, size: size, contentType: contentType);
  }
}

class _Uploader implements MediaUploader {
  final uploads = <int>[];

  @override
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType}) async {
    uploads.add(bytes.length);
    return UploadedImage('c${uploads.length}');
  }

  @override
  Future<UploadedMedia> uploadStepMedia(
    Stream<List<int>> bytes, {
    required int size,
    required String contentType,
  }) async {
    uploads.add(size);
    final video = contentType.startsWith('video/');
    return UploadedMedia(
      id: 's${uploads.length}',
      isVideo: video,
      durationMs: video ? 24000 : null,
    );
  }
}
