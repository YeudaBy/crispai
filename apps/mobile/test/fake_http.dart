import 'dart:convert';

import 'package:dio/dio.dart';

/// Answers every request with the next canned (status, JSON) reply and records what was sent.
class FakeHttp implements HttpClientAdapter {
  FakeHttp(this.replies);
  final List<(int, Map<String, Object?>)> replies;
  final requests = <(String, String, Map<String, dynamic>)>[];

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
    final (status, body) = replies[(requests.length - 1).clamp(0, replies.length - 1)];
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

/// The API's `Me` for the test account, with [handle].
Map<String, Object?> meJson({String handle = 'noa_cooks'}) => {
  'id': 'u1',
  'handle': handle,
  'display_name': 'נועה כהן',
  'avatar_url': null,
  'default_avatar': 'whisk',
  'is_verified_creator': false,
  'bio': null,
  'links': <Object>[],
  'recipe_count': 0,
  'follower_count': 0,
  'following_count': 0,
  'created_at': '2026-12-11T00:00:00Z',
  'email': 'noa@example.com',
  'email_verified': true,
  'role': 'member',
  'locale': 'he',
  'measurement_system': 'metric',
  'activity_visibility': 'followers',
};
