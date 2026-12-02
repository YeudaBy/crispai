import 'dart:convert';

import 'package:crispai/core/api.dart';
import 'package:crispai/core/token_store.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const me = {
  'id': 'u1',
  'handle': 'noa_cooks',
  'display_name': 'נועה',
  'is_verified_creator': false,
  'bio': null,
  'links': <Object>[],
  'recipe_count': 3,
  'follower_count': 7,
  'following_count': 1,
  'created_at': '2026-11-01T10:00:00Z',
  'email': 'noa@example.com',
  'email_verified': true,
  'role': 'member',
  'locale': 'he',
  'measurement_system': 'metric',
};

/// Answers `/v1/me` according to [mode]: online, offline, or with a revoked session.
class _Server implements HttpClientAdapter {
  String mode = 'online';

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<List<int>>? body,
    Future<void>? cancel,
  ) async {
    if (mode == 'offline') {
      throw DioException.connectionError(requestOptions: o, reason: 'no network');
    }
    if (mode == 'expired') {
      // The access token expired; the refresh token still works once.
      if (o.path.endsWith('/v1/auth/refresh')) {
        return ResponseBody.fromString(
          jsonEncode({'access_token': 'a2', 'refresh_token': 'r2'}),
          200,
          headers: {
            'content-type': ['application/json'],
          },
        );
      }
      if (o.headers['Authorization'] != 'Bearer a2') {
        return ResponseBody.fromString(
          jsonEncode({'code': 'token_expired'}),
          401,
          headers: {
            'content-type': ['application/json'],
          },
        );
      }
    }
    if (mode == 'revoked') {
      return ResponseBody.fromString(
        jsonEncode({'code': 'invalid_token'}),
        401,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(me),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late MemoryTokenStore store;
  late _Server server;

  ProviderContainer container() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = server;
    dio.interceptors.add(AuthInterceptor(dio, store));
    final c = ProviderContainer(
      retry: (_, _) => null, // the app retries a failed session; tests want the error
      overrides: [
        tokenStoreProvider.overrideWithValue(store),
        apiProvider.overrideWithValue(api.CrispaiApi(dio: dio)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() async {
    store = MemoryTokenStore();
    await store.write(access: 'a', refresh: 'r');
    server = _Server();
  });

  test('online: signs in from /me and remembers the profile', () async {
    final viewer = await container().read(sessionProvider.future);
    expect(viewer!.handle, 'noa_cooks');
    final cached = jsonDecode((await store.readProfile())!) as Map;
    expect(cached['id'], 'u1');
    expect(cached.containsKey('email'), isFalse); // only what the app shows
  });

  test('offline: starts signed in from the remembered profile', () async {
    await container().read(sessionProvider.future); // once online
    server.mode = 'offline';
    final viewer = await container().read(sessionProvider.future);
    expect(viewer!.id, 'u1');
    expect(viewer.displayName, 'נועה');
    expect(viewer.followerCount, 7);
  });

  test('offline without a remembered profile: the error surfaces', () async {
    server.mode = 'offline';
    await expectLater(container().read(sessionProvider.future), throwsA(isA<DioException>()));
  });

  test('an expired access token is refreshed, rotated and the request retried', () async {
    server.mode = 'expired';
    final viewer = await container().read(sessionProvider.future);
    expect(viewer!.id, 'u1');
    final tokens = await store.read();
    expect((tokens!.access, tokens.refresh), ('a2', 'r2'));
  });

  test('a revoked session signs out and forgets the profile', () async {
    await container().read(sessionProvider.future);
    server.mode = 'revoked';
    expect(await container().read(sessionProvider.future), isNull);
    expect(await store.read(), isNull);
    expect(await store.readProfile(), isNull);
  });

  test('signing out forgets the profile', () async {
    final c = container();
    await c.read(sessionProvider.future);
    server.mode = 'offline'; // logout is best effort
    await c.read(sessionProvider.notifier).signOut();
    expect(await store.readProfile(), isNull);
    expect(c.read(sessionProvider).value, isNull);
  });
}
