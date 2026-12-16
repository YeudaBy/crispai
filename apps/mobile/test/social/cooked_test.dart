import 'dart:typed_data';

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/media_upload.dart';
import 'package:crispai/features/social/cooked_composer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

/// A 1×1 transparent PNG, so the previews decode.
final _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

class _Uploader implements MediaUploader {
  final types = <String>[];

  @override
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType}) async {
    types.add(contentType);
    return UploadedImage('m${types.length}');
  }

  @override
  Future<UploadedMedia> uploadStepMedia(
    Stream<List<int>> bytes, {
    required int size,
    required String contentType,
  }) => throw UnimplementedError();
}

Future<void> _pump(
  WidgetTester tester,
  String location, {
  required FakeSocialRepository social,
  required _Uploader uploader,
  List<int>? asked,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      ...fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer, social: social),
      mediaUploaderProvider.overrideWithValue(uploader),
      // The person picks five photos; the picker is told how many still fit.
      cookedPhotoPickerProvider.overrideWithValue((max) async {
        asked?.add(max);
        return [for (var i = 0; i < 5; i++) (bytes: _png, contentType: 'image/png')];
      }),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push(location);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('"I made this" shares up to four photos, a note and a tag', (tester) async {
    final social = FakeSocialRepository();
    final uploader = _Uploader();
    final asked = <int>[];
    await _pump(
      tester,
      '/r/r1/comments?tab=cooked',
      social: social,
      uploader: uploader,
      asked: asked,
    );
    expect(find.textContaining('עוד אף אחד'), findsOneWidget);

    await tester.tap(find.text('בישלתי את זה!'));
    await tester.pumpAndSettle();
    expect(find.text('הכנתם? איך יצא?'), findsOneWidget);
    // Nothing to share yet.
    expect(find.text('שיתוף ההכנה'), findsOneWidget);
    await tester.tap(find.text('שיתוף ההכנה'));
    await tester.pumpAndSettle();
    expect(social.cooked_, isEmpty);

    await tester.tap(find.bySemanticsLabel('הוספת תמונה'));
    await tester.pumpAndSettle();
    expect(asked, [4]);
    expect(find.bySemanticsLabel(RegExp(r'^הסרת תמונה \d$')), findsNWidgets(4));
    // Four is the most: no more "add" tile.
    expect(find.bySemanticsLabel('עוד תמונה'), findsNothing);
    await tester.tap(find.bySemanticsLabel('הסרת תמונה 2'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^הסרת תמונה \d$')), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'הוספתי פלפל חריף');
    await tester.tap(find.text('יצא קל'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('שיתוף ההכנה'));
    await tester.pumpAndSettle();

    expect(uploader.types, ['image/png', 'image/png', 'image/png']);
    final post = social.cooked_.single;
    expect(post.note, 'הוספתי פלפל חריף. יצא קל');
    expect(post.photoUrls, hasLength(3));
    expect(social.cookedStars, isNull);
    // The sheet closed and the post is in the list.
    expect(find.text('הוספתי פלפל חריף. יצא קל'), findsOneWidget);
  });

  testWidgets('a post from the rate card carries the stars', (tester) async {
    final social = FakeSocialRepository();
    await _pump(tester, '/r/r1', social: social, uploader: _Uploader());
    await tester.scrollUntilVisible(
      find.text('שיתוף ההכנה'),
      300,
      scrollable: find
          .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(find.bySemanticsLabel('4 כוכבים'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'יצא מעולה');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('שיתוף ההכנה'));
    await tester.tap(find.text('שיתוף ההכנה'));
    await tester.pumpAndSettle();

    expect(social.cookedStars, 4);
    expect(social.cooked_.single.note, 'יצא מעולה');
    expect(find.text('איזה כיף! תודה ששיתפתם.'), findsOneWidget);
  });

  testWidgets('posts show their stars and photos', (tester) async {
    final social = FakeSocialRepository();
    await social.addCooked('r1', note: 'טעים', mediaIds: ['a', 'b', 'c', 'd'], stars: 5);
    await _pump(tester, '/r/r1/comments?tab=cooked', social: social, uploader: _Uploader());
    expect(find.text('טעים'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Semantics && w.properties.label == '5 מתוך 5 כוכבים'),
      findsOneWidget,
    );
    expect(find.byType(Image), findsAtLeastNWidgets(4));
  });
}
