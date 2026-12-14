import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config.dart';
import 'token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

/// The generated API client, with bearer auth and transparent token refresh.
final apiProvider = Provider<CrispaiApi>((ref) {
  final store = ref.watch(tokenStoreProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept-Language': 'he', clientHeader: clientHeaderValue()},
    ),
  );
  dio.interceptors.add(AuthInterceptor(dio, store));
  return CrispaiApi(dio: dio);
});

/// Tells the API which app and version made a request, for usage stats by version.
/// It names no user or device.
const clientHeader = 'X-Crispi-Client';

/// `android/0.1.52`, or `ios/…`; `other/…` on platforms the API does not count.
String clientHeaderValue({TargetPlatform? platform, String version = AppConfig.appVersion}) {
  final name = switch (platform ?? defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => 'other',
  };
  return '$name/$version';
}

/// Adds the access token; on a 401 refreshes once (rotating the refresh token) and retries.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._dio, this._store);

  final Dio _dio;
  final TokenStore _store;
  static const _retried = 'crispai.retried';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final tokens = await _store.read();
    if (tokens != null && !options.path.contains('/v1/auth/')) {
      options.headers['Authorization'] = 'Bearer ${tokens.access}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final tokens = await _store.read();
    if (err.response?.statusCode != 401 ||
        tokens == null ||
        request.extra[_retried] == true ||
        request.path.contains('/v1/auth/')) {
      return handler.next(err);
    }
    try {
      final refreshed = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/refresh',
        data: {'refresh_token': tokens.refresh},
        options: Options(extra: {_retried: true}),
      );
      final body = refreshed.data!;
      await _store.write(
        access: body['access_token'] as String,
        refresh: body['refresh_token'] as String,
      );
      request.extra[_retried] = true;
      request.headers['Authorization'] = 'Bearer ${body['access_token']}';
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException {
      await _store.clear();
      handler.next(err);
    }
  }
}

/// A short, stable error code from an RFC 9457 problem response (e.g. `invalid_credentials`).
/// The codes of a problem's field errors, like `password_breached`.
Set<String> problemFieldCodes(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    final errors = data is Map ? data['errors'] : null;
    if (errors is List) {
      return {
        for (final e in errors)
          if (e is Map && e['code'] is String) e['code'] as String,
      };
    }
  }
  return const {};
}

/// The code of each field error, keyed by the field's name (the last part of its `loc`), like
/// `{'password': 'password_breached'}`.
Map<String, String> problemFieldErrors(Object error) {
  final fields = <String, String>{};
  if (error is DioException) {
    final data = error.response?.data;
    final errors = data is Map ? data['errors'] : null;
    if (errors is List) {
      for (final e in errors) {
        if (e is! Map) continue;
        final loc = e['loc'];
        final code = e['code'];
        if (loc is List && loc.isNotEmpty && code is String) fields['${loc.last}'] = code;
      }
    }
  }
  return fields;
}

String? problemCode(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['code'] is String) return data['code'] as String;
  }
  return null;
}
