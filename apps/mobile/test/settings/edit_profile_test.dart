import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/api.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../fake_http.dart';
import '../fakes.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeHttp http, {
  String path = '/settings/profile',
  Viewer? viewer = sampleViewer,
}) async {
  // Tall enough that the whole form, under the photos, is built.
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = http;
  final container = ProviderContainer(
    overrides: [
      ...fakeOverrides(FakeRecipeRepository(), viewer: viewer),
      apiProvider.overrideWithValue(CrispaiApi(dio: dio)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  container.read(routerProvider).go(path);
  await tester.pumpAndSettle();
  return container;
}

Finder get _usernameField => find.widgetWithText(TextField, 'שם משתמש');

Future<void> _tapSave(WidgetTester tester) async {
  final save = find.widgetWithText(ShadButton, 'שמירה');
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
}

ShadButton _saveButton(WidgetTester tester) =>
    tester.widget<ShadButton>(find.widgetWithText(ShadButton, 'שמירה'));

void main() {
  testWidgets('the profile saves a new username, typed with an @ and capitals', (tester) async {
    final http = FakeHttp([(200, meJson(handle: 'noa_bakes'))]);
    final container = await _pump(tester, http);

    expect(find.text('noa_cooks'), findsOneWidget);
    expect(_saveButton(tester).onPressed, isNull); // nothing changed yet

    await tester.enterText(_usernameField, '@Noa_Bakes');
    await tester.pump();
    await _tapSave(tester);
    await tester.pumpAndSettle();

    final (method, path, sent) = http.requests.single;
    expect((method, path), ('PATCH', '/v1/me'));
    expect(sent, {'handle': 'noa_bakes'});
    expect(container.read(sessionProvider).value?.handle, 'noa_bakes');
    expect(find.text('הפרופיל עודכן.'), findsOneWidget);
    expect(_saveButton(tester).onPressed, isNull);
  });

  testWidgets('an invalid username is caught before sending', (tester) async {
    final http = FakeHttp([(200, meJson())]);
    await _pump(tester, http);

    await tester.enterText(_usernameField, 'נועה');
    await tester.pump();
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(http.requests, isEmpty);
    expect(
      find.text('אפשר להשתמש רק באותיות באנגלית, ספרות וקו תחתון, 3 עד 30 תווים.'),
      findsOneWidget,
    );
  });

  testWidgets('a taken username says so under the field', (tester) async {
    final http = FakeHttp([
      (409, {'code': 'handle_taken', 'status': 409, 'title': 'Conflict'}),
    ]);
    final container = await _pump(tester, http);

    await tester.enterText(_usernameField, 'dana');
    await tester.pump();
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('שם המשתמש הזה תפוס. נסו שם אחר.'), findsOneWidget);
    expect(container.read(sessionProvider).value?.handle, 'noa_cooks');
  });

  testWidgets('name and bio are saved together, and only what changed is sent', (tester) async {
    final http = FakeHttp([(200, meJson())]);
    await _pump(tester, http);

    await tester.enterText(find.widgetWithText(TextField, 'שם לתצוגה'), ' נועה כ. ');
    final bio = find.widgetWithText(TextField, 'כמה מילים עליכם');
    await tester.ensureVisible(bio);
    await tester.pumpAndSettle();
    await tester.enterText(bio, 'אופה לחם בשבת');
    await tester.pump();
    await _tapSave(tester);
    await tester.pumpAndSettle();

    final (method, path, sent) = http.requests.single;
    expect((method, path), ('PATCH', '/v1/me'));
    expect(sent, {'display_name': 'נועה כ.', 'bio': 'אופה לחם בשבת'});
  });

  testWidgets('picking a kitchen drawing saves it as the default avatar', (tester) async {
    final http = FakeHttp([(200, meJson())]);
    final container = await _pump(tester, http);

    // The account has the whisk; picking the rolling pin sends only that.
    expect(
      tester.getSemantics(find.bySemanticsLabel('מטרפה')),
      matchesSemantics(
        label: 'מטרפה',
        isSelected: true,
        isButton: true,
        hasSelectedState: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.bySemanticsLabel('מערוך'));
    await tester.pump();
    await _tapSave(tester);
    await tester.pumpAndSettle();

    final (method, path, sent) = http.requests.single;
    expect((method, path), ('PATCH', '/v1/me'));
    expect(sent, {'default_avatar': 'rolling_pin'});
    expect(container.read(sessionProvider).value?.defaultAvatar, 'whisk'); // what the server said
  });

  testWidgets('an empty display name is caught before sending', (tester) async {
    final http = FakeHttp([(200, meJson())]);
    await _pump(tester, http);

    await tester.enterText(find.widgetWithText(TextField, 'שם לתצוגה'), '   ');
    await tester.pump();
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(http.requests, isEmpty);
    expect(find.text('צריך שם לתצוגה.'), findsOneWidget);
  });

  testWidgets('sign-in takes a username and sends it as login', (tester) async {
    final http = FakeHttp([
      (
        200,
        {
          'token_type': 'bearer',
          'access_token': 'access-1',
          'expires_in': 900,
          'refresh_token': 'refresh-1',
          'refresh_expires_at': '2027-01-01T00:00:00Z',
          'is_new_user': false,
          'user': meJson(),
        },
      ),
    ]);
    final container = await _pump(tester, http, path: '/login', viewer: null);

    await tester.enterText(find.widgetWithText(TextFormField, 'אימייל או שם משתמש'), ' noa_cooks ');
    await tester.enterText(find.widgetWithText(TextFormField, 'סיסמה'), 'correct horse');
    await tester.tap(find.widgetWithText(ShadButton, 'התחברות'));
    await tester.pumpAndSettle();

    final (_, path, sent) = http.requests.single;
    expect(path, '/v1/auth/login');
    expect(sent['login'], 'noa_cooks');
    expect(sent.containsKey('email'), isFalse);
    expect(container.read(sessionProvider).value?.handle, 'noa_cooks');
  });

  testWidgets('removing a photo sends null, and the banner comes back from the API', (
    tester,
  ) async {
    final http = FakeHttp([
      (200, {...meJson(), 'banner_url': 'https://media.test/b.webp'}),
      (200, meJson()),
    ]);
    final container = await _pump(tester, http);
    final session = container.read(sessionProvider.notifier);

    await tester.runAsync(() => session.setPhoto(ProfilePhoto.banner, 'm7'));
    expect(http.requests.last.$2, '/v1/me');
    expect(http.requests.last.$3, {'banner_media_id': 'm7'});
    expect(container.read(sessionProvider).value?.bannerUrl, 'https://media.test/b.webp');

    await tester.runAsync(() => session.setPhoto(ProfilePhoto.avatar, null));
    expect(http.requests.last.$1, 'PATCH');
    expect(http.requests.last.$3, {'avatar_media_id': null});
    expect(container.read(sessionProvider).value?.bannerUrl, isNull);
  });
}
