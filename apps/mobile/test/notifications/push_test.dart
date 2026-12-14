import 'dart:convert';

import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/api.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/notifications/push.dart';
import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes.dart';

const _recipe = '0d7a4c1e-2b3f-4a5d-9e8f-1a2b3c4d5e6f';

/// The API, by path: push config, device registration and notification settings.
class _PushApi implements HttpClientAdapter {
  _PushApi({this.android = true});

  bool android;
  Map<String, Object?> settings = {
    'push': {
      'follow': true,
      'like': false,
      'comment': true,
      'reply': true,
      'mention': true,
      'fork': true,
      'cooked': true,
    },
  };
  final requests = <(String, String, Map<String, dynamic>)>[];

  List<String> get calls => [for (final (m, p, _) in requests) '$m $p'];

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
    requests.add((options.method, options.path, sent));
    final (int status, Object? body) = switch ((options.method, options.path)) {
      ('GET', '/v1/push/config') => (
        200,
        {
          'web': {'enabled': false, 'vapid_public_key': null},
          'android': android,
        },
      ),
      ('POST', '/v1/push/devices') => (
        200,
        {
          'id': '7f000000-0000-4000-8000-000000000001',
          'platform': 'android',
          'created_at': '2026-12-14T00:00:00Z',
          'last_used_at': '2026-12-14T00:00:00Z',
        },
      ),
      ('POST', '/v1/push/devices/remove') => (204, null),
      ('POST', '/v1/auth/logout') => (204, null),
      ('GET', '/v1/notifications/settings') => (200, settings),
      ('PUT', '/v1/notifications/settings') => (200, settings = {...settings, ...sent}),
      _ => (404, {'title': 'Not found'}),
    };
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required _PushApi http,
  required FakePushSource push,
  Viewer? viewer = sampleViewer,
  String? path,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = http;
  final container = ProviderContainer(
    overrides: [
      ...fakeOverrides(FakeRecipeRepository(), viewer: viewer, push: push),
      apiProvider.overrideWithValue(CrispaiApi(dio: dio)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CrispApp()));
  if (path != null) container.read(routerProvider).go(path);
  await tester.pumpAndSettle();
  return container;
}

/// Lets the async work a tap started (saving, the API calls) finish.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

String _location(ProviderContainer container) =>
    container.read(routerProvider).state.uri.toString();

void main() {
  group('pushLocation', () {
    PushMessage message(String path, [String? tag]) =>
        PushMessage(title: 't', body: 'b', path: path, tag: tag);

    test('opens the recipe, its comments or its cooks by type', () {
      expect(pushLocation(message('/r/$_recipe', 'like:$_recipe')), '/r/$_recipe');
      expect(pushLocation(message('/r/$_recipe', 'fork:x')), '/r/$_recipe');
      expect(pushLocation(message('/r/$_recipe', 'comment:$_recipe')), '/r/$_recipe/comments');
      expect(pushLocation(message('/r/$_recipe', 'reply:$_recipe')), '/r/$_recipe/comments');
      expect(
        pushLocation(message('/r/$_recipe', 'cooked:$_recipe')),
        '/r/$_recipe/comments?tab=cooked',
      );
    });

    test('opens a profile or the inbox, and home for pages the app does not have', () {
      expect(pushLocation(message('/@dana', 'follow:dana')), '/u/dana');
      expect(pushLocation(message('/kitchen', 'announcement:1')), '/');
      expect(pushLocation(message('/notifications', 'announcement:2')), '/notifications');
      expect(pushLocation(message('/search?q=soup')), '/search?q=soup');
    });
  });

  testWidgets('a signed-in phone registers its token, and again when it changes', (tester) async {
    final http = _PushApi();
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push);

    expect(container.read(pushControllerProvider).value, PushStatus.on);
    expect(push.permissionAsks, 1);
    final (_, _, sent) = http.requests.firstWhere((r) => r.$2 == '/v1/push/devices');
    expect(sent, {'platform': 'android', 'token': 'fcm-token-1'});

    push.refreshToken('fcm-token-2');
    await tester.pumpAndSettle();
    expect(http.requests.last.$3, {'platform': 'android', 'token': 'fcm-token-2'});
  });

  testWidgets('nothing is registered while the server cannot send', (tester) async {
    final http = _PushApi(android: false);
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push, path: '/settings');

    expect(container.read(pushControllerProvider).value, PushStatus.unavailable);
    expect(push.permissionAsks, 0);
    expect(http.calls, isNot(contains('POST /v1/push/devices')));
    expect(find.text('התראות בטלפון הזה'), findsNothing);
  });

  testWidgets('signed out, the app asks for nothing', (tester) async {
    final http = _PushApi();
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push, viewer: null);

    expect(container.read(pushControllerProvider).value, PushStatus.unavailable);
    expect(push.permissionAsks, 0);
    expect(http.requests, isEmpty);
  });

  testWidgets('turning push off in settings removes this phone, and on adds it back', (
    tester,
  ) async {
    final http = _PushApi();
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push, path: '/settings');

    final row = find.text('התראות בטלפון הזה');
    await tester.ensureVisible(row);
    await tester.tap(row);
    await _settle(tester);
    expect(container.read(pushControllerProvider).value, PushStatus.off);
    expect(http.requests.last.$2, '/v1/push/devices/remove');
    expect(http.requests.last.$3, {'token': 'fcm-token-1'});

    await tester.tap(row);
    await _settle(tester);
    expect(container.read(pushControllerProvider).value, PushStatus.on);
    expect(http.requests.last.$2, '/v1/push/devices');
  });

  testWidgets('a refused permission says how to allow it', (tester) async {
    final http = _PushApi();
    final push = FakePushSource(allowed: false);
    final container = await _pump(tester, http: http, push: push, path: '/settings');

    expect(container.read(pushControllerProvider).value, PushStatus.blocked);
    expect(http.calls, isNot(contains('POST /v1/push/devices')));
    expect(find.textContaining('הטלפון חוסם התראות'), findsOneWidget);
  });

  testWidgets('signing out stops pushes to this phone first', (tester) async {
    final http = _PushApi();
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push);
    await container.read(tokenStoreProvider).write(access: 'a', refresh: 'r');
    expect(container.read(pushControllerProvider).value, PushStatus.on);

    final signedOut = container.read(sessionProvider.notifier).signOut();
    await _settle(tester); // lets the requests finish inside the fake clock
    await signedOut;
    final remove = http.calls.indexOf('POST /v1/push/devices/remove');
    expect(remove, isNonNegative);
    expect(remove, lessThan(http.calls.indexOf('POST /v1/auth/logout')));
  });

  testWidgets('a tapped push opens what it is about', (tester) async {
    final http = _PushApi();
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push);

    push.tap(const PushMessage(title: 'עוקב חדש', body: 'דנה התחיל/ה לעקוב', path: '/@dana'));
    await tester.pumpAndSettle();
    expect(_location(container), '/u/dana');
  });

  testWidgets('a push that started the app opens its recipe comments', (tester) async {
    final http = _PushApi();
    final push = FakePushSource(
      startedBy: PushMessage(
        title: 'תגובה חדשה',
        body: 'דנה הגיב/ה',
        path: '/r/$_recipe',
        tag: 'comment:$_recipe',
      ),
    );
    final container = await _pump(tester, http: http, push: push);
    expect(_location(container), '/r/$_recipe/comments');
  });

  testWidgets('a push while the app is open shows as a toast that opens it', (tester) async {
    final http = _PushApi();
    final push = FakePushSource();
    final container = await _pump(tester, http: http, push: push);

    push.deliver(
      const PushMessage(title: 'עוקב חדש', body: 'דנה התחיל/ה לעקוב אחריך', path: '/@dana'),
    );
    await _settle(tester);
    expect(find.text('דנה התחיל/ה לעקוב אחריך'), findsOneWidget);
    await tester.tap(find.text('פתיחה'));
    await tester.pumpAndSettle();
    expect(_location(container), '/u/dana');
  });

  testWidgets('choosing which kinds arrive saves only the push group', (tester) async {
    final http = _PushApi();
    final push = FakePushSource();
    await _pump(tester, http: http, push: push, path: '/settings/notifications');

    await tester.tap(find.text('לייק למתכון שלי'));
    await tester.pumpAndSettle();
    final (method, _, sent) = http.requests.last;
    expect(method, 'PUT');
    expect(sent.keys, ['push']);
    expect((sent['push'] as Map)['like'], isTrue);
    expect((sent['push'] as Map)['follow'], isTrue);
  });
}
