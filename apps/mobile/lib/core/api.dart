import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';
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
      headers: {'Accept-Language': 'he'},
    ),
  );
  dio.interceptors.add(AuthInterceptor(dio, store));
  return CrispaiApi(dio: dio);
});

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
      // A separate client without interceptors: a failed refresh going through this queued
      // interceptor would wait behind the very error handler waiting for it (a deadlock), and
      // the app would hang instead of signing out.
      final refresher = Dio(_dio.options.copyWith())..httpClientAdapter = _dio.httpClientAdapter;
      final refreshed = await refresher.post<Map<String, dynamic>>(
        '/v1/auth/refresh',
        data: {'refresh_token': tokens.refresh},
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
String? problemCode(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['code'] is String) return data['code'] as String;
  }
  return null;
}

/// True when the request never got an answer (no connection or a timeout), as opposed to the
/// server saying no. Callers fall back to what is stored on the device.
bool isOffline(Object error) =>
    error is DioException &&
    (error.response == null ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout);
