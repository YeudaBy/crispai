import 'dart:convert';

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/api.dart';
import 'package:crispai/core/token_store.dart';
import 'package:crispai/features/auth/google_auth.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/auth/welcome_screen.dart';
import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const _token = (idToken: 'google-id-token', nonce: 'n0nce');

final _authResult = {
  'token_type': 'bearer',
  'access_token': 'access-1',
  'expires_in': 900,
  'refresh_token': 'refresh-1',
  'refresh_expires_at': '2027-01-01T00:00:00Z',
  'is_new_user': true,
  'user': {
    'id': 'u9',
    'handle': 'yael',
    'display_name': 'יעל',
    'avatar_url': null,
    'default_avatar': 'whisk',
    'is_verified_creator': false,
    'bio': null,
    'links': <Object>[],
    'recipe_count': 0,
    'follower_count': 0,
    'following_count': 0,
    'created_at': '2026-12-11T00:00:00Z',
    'email': 'yael@example.com',
    'email_verified': true,
    'role': 'member',
    'locale': 'he',
    'measurement_system': 'metric',
    'activity_visibility': 'followers',
  },
};

/// Answers every request with one canned JSON response and records what was sent.
class _Api implements HttpClientAdapter {
  _Api(this.status, this.body);
  final int status;
  final Map<String, Object?> body;
  final requests = <(String, Map<String, dynamic>)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final sent = requestStream == null
        ? const <String, dynamic>{}
        : jsonDecode(utf8.decode(await requestStream.expand((c) => c).toList()))
              as Map<String, dynamic>;
    requests.add((options.path, sent));
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [status < 400 ? 'application/json' : 'application/problem+json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<(ProviderContainer, MemoryTokenStore)> _pumpLogin(
  WidgetTester tester, {
  required FakeGoogleAuth google,
  _Api? api,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = api ?? _Api(200, _authResult);
  final container = ProviderContainer(
    overrides: [
      ...fakeOverrides(FakeRecipeRepository(), google: google),
      apiProvider.overrideWithValue(CrispaiApi(dio: dio)),
    ],
  );
  addTearDown(container.dispose);
  final store = container.read(tokenStoreProvider) as MemoryTokenStore;
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  container.read(routerProvider).go('/login');
  await tester.pumpAndSettle();
  return (container, store);
}

void main() {
  testWidgets('continue with Google signs in, and a new account gets the welcome step', (
    tester,
  ) async {
    final api = _Api(200, _authResult);
    final (container, store) = await _pumpLogin(
      tester,
      google: FakeGoogleAuth(token: _token),
      api: api,
    );
    expect(find.text('או עם אימייל'), findsOneWidget);

    await tester.tap(find.text('המשך עם Google'));
    await tester.pumpAndSettle();

    final (path, sent) = api.requests.single;
    expect(path, '/v1/auth/oauth/google');
    expect(sent['id_token'], 'google-id-token');
    expect(sent['nonce'], 'n0nce');
    expect(sent['locale'], 'he');
    expect(sent['client'], 'android');
    expect((await store.read())?.access, 'access-1');
    expect(container.read(sessionProvider).value?.handle, 'yael');
    expect(find.text('המשך עם Google'), findsNothing); // left the sign-in screen
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('a sign-in that closes without a token says so', (tester) async {
    // Regression: an unregistered app signature closed the picker and the screen stayed silent.
    final api = _Api(200, _authResult);
    final google = FakeGoogleAuth(error: const GoogleSignInIncomplete());
    await _pumpLogin(tester, google: google, api: api);

    await tester.tap(find.text('המשך עם Google'));
    await tester.pumpAndSettle();

    expect(google.signIns, 1);
    expect(api.requests, isEmpty);
    expect(
      find.text('ההתחברות עם Google לא הושלמה. אפשר לנסות שוב או להיכנס עם אימייל.'),
      findsOneWidget,
    );
    expect(find.text('המשך עם Google'), findsOneWidget);
  });

  testWidgets('explains a Google account without a verified email', (tester) async {
    await _pumpLogin(
      tester,
      google: FakeGoogleAuth(token: _token),
      api: _Api(401, {'code': 'oauth_email_required', 'status': 401, 'title': 'Unauthorized'}),
    );

    await tester.tap(find.text('המשך עם Google'));
    await tester.pumpAndSettle();

    expect(
      find.text('חשבון ה-Google לא שיתף כתובת מייל מאומתת, ולכן אי אפשר להתחבר איתו.'),
      findsOneWidget,
    );
  });

  testWidgets('points to email when Google sign-in is unavailable', (tester) async {
    await _pumpLogin(tester, google: FakeGoogleAuth(error: const GoogleAuthUnavailable()));

    await tester.tap(find.text('המשך עם Google'));
    await tester.pumpAndSettle();

    expect(find.text('ההתחברות עם Google לא זמינה כרגע. אפשר להתחבר עם אימייל.'), findsOneWidget);
  });

  testWidgets('hides the Google button where it is not supported', (tester) async {
    await _pumpLogin(tester, google: FakeGoogleAuth(supported: false));
    expect(find.text('המשך עם Google'), findsNothing);
    expect(find.text('או עם אימייל'), findsNothing);
  });

  testWidgets('the Google button is a large enough target', (tester) async {
    await _pumpLogin(tester, google: FakeGoogleAuth(token: _token));
    final button = tester.getSize(
      find.ancestor(of: find.text('המשך עם Google'), matching: find.byType(ShadButton)),
    );
    expect(button.height, greaterThanOrEqualTo(48));
  });

  testWidgets('signing out also forgets the Google account', (tester) async {
    final google = FakeGoogleAuth(token: _token);
    final (container, store) = await _pumpLogin(tester, google: google);
    await tester.tap(find.text('המשך עם Google'));
    await tester.pumpAndSettle();

    final signedOut = container.read(sessionProvider.notifier).signOut();
    await tester.pumpAndSettle(); // lets the logout request finish inside the fake clock
    await signedOut;

    expect(google.signOuts, 1);
    expect(await store.read(), isNull);
    expect(container.read(sessionProvider).value, isNull);
  });
}
