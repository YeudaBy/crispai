import 'dart:convert';

import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';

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

  Map<String, Object?> toJson() => {
    'id': id,
    'handle': handle,
    'display_name': displayName,
    'email_verified': emailVerified,
    'recipe_count': recipeCount,
    'follower_count': followerCount,
  };

  factory Viewer.fromJson(Map<String, Object?> json) => Viewer(
    id: json['id']! as String,
    handle: json['handle']! as String,
    displayName: json['display_name']! as String,
    emailVerified: json['email_verified'] as bool? ?? false,
    recipeCount: json['recipe_count'] as int? ?? 0,
    followerCount: json['follower_count'] as int? ?? 0,
  );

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
      if (me.data == null) return null;
      final viewer = Viewer.fromMe(me.data!);
      await store.writeProfile(jsonEncode(viewer.toJson()));
      return viewer;
    } catch (error) {
      // Expired or revoked session (the interceptor already tried to refresh).
      if (await store.read() == null) return null;
      // No network: start signed in from the last known profile, so drafts, the offline
      // library and cooking progress stay available. The server still checks every request.
      if (isOffline(error)) {
        final cached = await store.readProfile();
        if (cached != null) {
          return Viewer.fromJson((jsonDecode(cached) as Map).cast<String, Object?>());
        }
      }
      rethrow;
    }
  }

  Future<void> _remember(api.AuthResult? result) async {
    if (result == null) throw StateError('empty auth response');
    final store = ref.read(tokenStoreProvider);
    await store.write(access: result.accessToken, refresh: result.refreshToken);
    final viewer = Viewer.fromMe(result.user);
    await store.writeProfile(jsonEncode(viewer.toJson()));
    state = AsyncData(viewer);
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
    state = const AsyncData(null);
  }
}
