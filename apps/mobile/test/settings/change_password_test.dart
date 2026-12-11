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

const _withPassword = Viewer(
  id: 'u1',
  handle: 'noa_cooks',
  displayName: 'נועה כהן',
  emailVerified: true,
  email: 'noa@example.com',
  signInMethods: ['google', 'password'],
);

const _googleOnly = Viewer(
  id: 'u1',
  handle: 'noa_cooks',
  displayName: 'נועה כהן',
  emailVerified: true,
  email: 'noa@example.com',
  signInMethods: ['google'],
);

Future<void> _pump(WidgetTester tester, FakeHttp http, Viewer viewer, String path) async {
  tester.view.physicalSize = const Size(390, 844);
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
}

Future<void> _fill(WidgetTester tester, String current, String next) async {
  await tester.enterText(find.widgetWithText(TextField, 'הסיסמה הנוכחית'), current);
  await tester.enterText(find.widgetWithText(TextField, 'סיסמה חדשה'), next);
  await tester.pump();
  await tester.tap(find.widgetWithText(ShadButton, 'שינוי סיסמה'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('account settings show how the account signs in', (tester) async {
    await _pump(tester, FakeHttp(const []), _withPassword, '/settings');
    expect(find.text('מתחברים עם'), findsOneWidget);
    expect(find.text('Google · אימייל וסיסמה'), findsOneWidget);
    expect(find.widgetWithText(ShadButton, 'שינוי סיסמה'), findsOneWidget);
  });

  testWidgets('an account without a password explains how to set one', (tester) async {
    await _pump(tester, FakeHttp(const []), _googleOnly, '/settings');
    expect(find.widgetWithText(ShadButton, 'שינוי סיסמה'), findsNothing);
    expect(find.textContaining('לחשבון הזה אין סיסמה'), findsOneWidget);
  });

  testWidgets('changing the password sends both and confirms', (tester) async {
    final http = FakeHttp([(204, {})]);
    await _pump(tester, http, _withPassword, '/settings/password');
    await _fill(tester, 'old secret', 'a much longer secret');

    final (method, path, sent) = http.requests.single;
    expect((method, path), ('POST', '/v1/me/password'));
    expect(sent, {'current_password': 'old secret', 'new_password': 'a much longer secret'});
    expect(find.text('הסיסמה עודכנה.'), findsOneWidget);
  });

  testWidgets('a wrong current password says so under the field', (tester) async {
    final http = FakeHttp([
      (403, {'code': 'invalid_password', 'status': 403, 'title': 'Forbidden'}),
    ]);
    await _pump(tester, http, _withPassword, '/settings/password');
    await _fill(tester, 'wrong', 'a much longer secret');
    expect(find.text('הסיסמה הנוכחית שגויה.'), findsOneWidget);
  });

  testWidgets('a breached new password asks for another one', (tester) async {
    final http = FakeHttp([
      (
        422,
        {
          'code': 'validation_error',
          'status': 422,
          'title': 'Unprocessable',
          'errors': [
            {
              'loc': ['body', 'new_password'],
              'code': 'password_breached',
              'message': 'breached',
            },
          ],
        },
      ),
    ]);
    await _pump(tester, http, _withPassword, '/settings/password');
    await _fill(tester, 'old secret', 'password12345');
    expect(find.text('הסיסמה הזו נחשפה בדליפת מידע. בחרו סיסמה אחרת.'), findsOneWidget);
  });

  testWidgets('a short new password is caught before sending', (tester) async {
    final http = FakeHttp(const []);
    await _pump(tester, http, _withPassword, '/settings/password');
    await _fill(tester, 'old secret', 'short');
    expect(http.requests, isEmpty);
    expect(find.text('צריך לפחות 10 תווים.'), findsOneWidget);
  });
}
