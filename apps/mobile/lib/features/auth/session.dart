import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import 'google_auth.dart';

class Viewer {
  const Viewer({
    required this.id,
    required this.handle,
    required this.displayName,
    required this.emailVerified,
    this.recipeCount = 0,
    this.followerCount = 0,
  });

  final String id;
  final String handle;
  final String displayName;
  final bool emailVerified;
  final int recipeCount;
  final int followerCount;

  factory Viewer.fromMe(api.Me me) => Viewer(
    id: me.id,
    handle: me.handle,
    displayName: me.displayName,
    emailVerified: me.emailVerified,
    recipeCount: me.recipeCount,
    followerCount: me.followerCount,
  );
}

api.ClientKind get _clientKind =>
    defaultTargetPlatform == TargetPlatform.iOS ? api.ClientKind.ios : api.ClientKind.android;

/// The signed-in user (null when signed out). Restored from secure storage on start.
final sessionProvider = AsyncNotifierProvider<SessionController, Viewer?>(SessionController.new);

class SessionController extends AsyncNotifier<Viewer?> {
  @override
  Future<Viewer?> build() async {
    final store = ref.read(tokenStoreProvider);
    if (await store.read() == null) return null;
    try {
      final me = await ref.read(apiProvider).getMeApi().meGet();
      return me.data == null ? null : Viewer.fromMe(me.data!);
    } catch (_) {
      // Expired or revoked session (the interceptor already tried to refresh).
      if (await store.read() == null) return null;
      rethrow;
    }
  }

  Future<void> _remember(api.AuthResult? result) async {
    if (result == null) throw StateError('empty auth response');
    await ref
        .read(tokenStoreProvider)
        .write(access: result.accessToken, refresh: result.refreshToken);
    state = AsyncData(Viewer.fromMe(result.user));
  }

  /// Throws on failure; read the reason with `problemCode(error)`.
  Future<void> signIn(String email, String password) async {
    final response = await ref
        .read(apiProvider)
        .getAuthApi()
        .authLogin(
          loginRequest: api.LoginRequest(
            (b) => b
              ..email = email.trim()
              ..password = password
              ..client = _clientKind,
          ),
        );
    await _remember(response.data);
  }

  Future<void> signUp(String email, String password, String displayName) async {
    final response = await ref
        .read(apiProvider)
        .getAuthApi()
        .authRegister(
          registerRequest: api.RegisterRequest(
            (b) => b
              ..email = email.trim()
              ..password = password
              ..displayName = displayName.trim()
              ..locale = 'he'
              ..client = _clientKind,
          ),
        );
    await _remember(response.data);
  }

  /// Signs in (or signs up) with Google's account picker. Returns false when the person backs
  /// out of the picker. Throws [GoogleAuthUnavailable], or an API error for `problemCode`.
  Future<bool> signInWithGoogle() async {
    final token = await ref.read(googleAuthProvider).signIn();
    if (token == null) return false;
    final response = await ref
        .read(apiProvider)
        .getAuthApi()
        .authOauthLogin(
          provider: api.AuthProvider.google,
          oAuthLoginRequest: api.OAuthLoginRequest(
            (b) => b
              ..idToken = token.idToken
              ..nonce = token.nonce
              ..locale = 'he'
              ..client = _clientKind,
          ),
        );
    await _remember(response.data);
    return true;
  }

  Future<void> signOut() async {
    final store = ref.read(tokenStoreProvider);
    final tokens = await store.read();
    if (tokens != null) {
      try {
        await ref
            .read(apiProvider)
            .getAuthApi()
            .authLogout(logoutRequest: api.LogoutRequest((b) => b.refreshToken = tokens.refresh));
      } catch (_) {
        // Signing out locally is what matters.
      }
    }
    await store.clear();
    try {
      await ref.read(googleAuthProvider).signOut();
    } catch (_) {
      // Only stops Google from picking the same account automatically next time.
    }
    state = const AsyncData(null);
  }
}
