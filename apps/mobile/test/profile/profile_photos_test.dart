import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/media_upload.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/profile/photo_cropper.dart';
import 'package:crispai/features/profile/profile_photos.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

class _Uploader implements MediaUploader {
  final uploads = <(int, String)>[];

  @override
  Future<UploadedImage> uploadImage(Uint8List bytes, {required String contentType}) async {
    uploads.add((bytes.length, contentType));
    return UploadedImage('m${uploads.length}');
  }

  @override
  Future<UploadedMedia> uploadStepMedia(
    Stream<List<int>> bytes, {
    required int size,
    required String contentType,
  }) => throw UnimplementedError();
}

/// Records photo changes and keeps the viewer up to date, as the real session does.
class _PhotoSession extends FakeSession {
  _PhotoSession(super.viewer);
  final changes = <(ProfilePhoto, String?)>[];

  @override
  Future<void> setPhoto(ProfilePhoto which, String? mediaId) async {
    changes.add((which, mediaId));
    final v = state.value!;
    String? url(String? id) => id == null ? null : 'https://media.test/$id.webp';
    state = AsyncData(
      Viewer(
        id: v.id,
        handle: v.handle,
        displayName: v.displayName,
        emailVerified: v.emailVerified,
        defaultAvatar: v.defaultAvatar,
        avatarUrl: which == ProfilePhoto.avatar ? url(mediaId) : v.avatarUrl,
        bannerUrl: which == ProfilePhoto.banner ? url(mediaId) : v.bannerUrl,
      ),
    );
  }
}

Future<(_Uploader, _PhotoSession, List<CropShape>)> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final uploader = _Uploader();
  final session = _PhotoSession(sampleViewer);
  final asked = <CropShape>[];
  final container = ProviderContainer(
    overrides: [
      ...fakeOverrides(FakeRecipeRepository()),
      sessionProvider.overrideWith(() => session),
      mediaUploaderProvider.overrideWithValue(uploader),
      photoChooserProvider.overrideWithValue((context, shape, title) async {
        asked.add(shape);
        return Uint8List.fromList(List.filled(42, 7));
      }),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  await tester.pumpAndSettle();
  container.read(routerProvider).push('/settings/profile');
  await tester.pumpAndSettle();
  return (uploader, session, asked);
}

void main() {
  testWidgets('a banner is cropped wide, uploaded and saved, then can be removed', (tester) async {
    final (uploader, session, asked) = await _pump(tester);
    expect(find.text('כאן תופיע תמונה רחבה בראש העמוד שלכם'), findsOneWidget);
    // No photo yet: only the edit icon, no delete.
    expect(find.byTooltip('הסרת הבאנר'), findsNothing);
    await tester.tap(find.byTooltip('הוספת באנר'));
    await tester.pumpAndSettle();
    expect(asked, [CropShape.wide]);
    expect(uploader.uploads, [(42, 'image/png')]);
    expect(session.changes, [(ProfilePhoto.banner, 'm1')]);
    expect(find.text('הבאנר נשמר.'), findsOneWidget);

    expect(find.byTooltip('החלפת הבאנר'), findsOneWidget);
    await tester.tap(find.byTooltip('הסרת הבאנר'));
    await tester.pumpAndSettle();
    expect(session.changes.last, (ProfilePhoto.banner, null));
    expect(find.byTooltip('הוספת באנר'), findsOneWidget);
    expect(find.byTooltip('הסרת הבאנר'), findsNothing);
  });

  testWidgets('a profile photo is cropped round', (tester) async {
    final (uploader, session, asked) = await _pump(tester);
    expect(find.byTooltip('הסרת התמונה'), findsNothing);
    await tester.tap(find.byTooltip('העלאת תמונת פרופיל'));
    await tester.pumpAndSettle();
    expect(asked, [CropShape.circle]);
    expect(session.changes, [(ProfilePhoto.avatar, 'm1')]);
    expect(find.byTooltip('החלפת התמונה'), findsOneWidget);
    expect(find.byTooltip('הסרת התמונה'), findsOneWidget);
  });

  testWidgets('the cropped photo is the frame, never larger than the photo', (tester) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
          .drawRect(const Rect.fromLTWH(0, 0, 400, 200), Paint()..color = const Color(0xFF336699));
      final picture = recorder.endRecording();
      final source = await picture.toImage(400, 200);
      final png = await renderCrop(source, const Rect.fromLTWH(100, 0, 200, 200), CropShape.circle);
      final codec = await ui.instantiateImageCodec(png);
      final out = (await codec.getNextFrame()).image;
      expect((out.width, out.height), (200, 200));
      final wide = await renderCrop(source, const Rect.fromLTWH(0, 0, 400, 133), CropShape.wide);
      final wideOut = (await (await ui.instantiateImageCodec(wide)).getNextFrame()).image;
      expect((wideOut.width, wideOut.height), (400, 133));
    });
  });
}
