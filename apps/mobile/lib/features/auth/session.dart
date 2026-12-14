import 'package:built_value/serializer.dart' show FullType;
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../activity/activity_repository.dart'
    show ActivityVisibility, activityRepositoryProvider, activityVisibilityFrom;
import '../notifications/push.dart' show pushRegistrationProvider;
import '../recipes/domain.dart' show avatarKey;
import '../settings/units.dart' show Units, unitsFrom, unitsRepositoryProvider;
import 'google_auth.dart';

class Viewer {
  const Viewer({
    required this.id,
    required this.handle,
    required this.displayName,
    required this.emailVerified,
    this.email,
    this.bio,
    this.avatarUrl,
    this.bannerUrl,
    this.defaultAvatar,
    this.recipeCount = 0,
    this.followerCount = 0,
    this.signInMethods = const [],
    this.activityVisibility = ActivityVisibility.followers,
    this.units = Units.metric,
  });

  final String id;
  final String handle;
  final String displayName;
  final bool emailVerified;
  final String? email;
  final String? bio;
  final String? avatarUrl;

  /// The wide photo across the top of their profile.
  final String? bannerUrl;

  /// The kitchen drawing shown without a photo (`pot`, `whisk`…).
  final String? defaultAvatar;
  final int recipeCount;
  final int followerCount;

  /// How the account signs in: `password`, `google`, `apple`. Without `password` there is no
  /// password to change.
  final List<String> signInMethods;

  bool get hasPassword => signInMethods.contains('password');

  /// Who sees what they make, publish and comment on in the activity feed.
  final ActivityVisibility activityVisibility;

  /// Metric or imperial: how quantities in recipes are shown to them.
  final Units units;

  factory Viewer.fromMe(api.Me me) => Viewer(
    id: me.id,
    handle: me.handle,
    displayName: me.displayName,
    emailVerified: me.emailVerified,
    email: me.email,
    bio: me.bio,
    avatarUrl: me.avatarUrl,
    bannerUrl: me.bannerUrl,
    defaultAvatar: avatarKey(me.defaultAvatar),
    recipeCount: me.recipeCount,
    followerCount: me.followerCount,
    signInMethods: [for (final m in me.signInMethods) m.name],
    activityVisibility: activityVisibilityFrom(me.activityVisibility),
    units: unitsFrom(me.measurementSystem),
  );
}

/// Usernames are typed with or without the @ and in any case; the API keeps them lower case.
String normalizeHandle(String value) => value.trim().replaceFirst(RegExp('^@+'), '').toLowerCase();

/// The API's rule for usernames: 3–30 of a–z, 0–9 and _.
bool isValidHandle(String handle) => RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(handle);

api.ClientKind get _clientKind =>
    defaultTargetPlatform == TargetPlatform.iOS ? api.ClientKind.ios : api.ClientKind.android;

/// The round photo next to their name, or the wide one across the top of their profile.
enum ProfilePhoto { avatar, banner }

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

  /// [login] is an email address or a username. Throws on failure; read the reason with
  /// `problemCode(error)`.
  Future<void> signIn(String login, String password) async {
    final response = await ref
        .read(apiProvider)
        .getAuthApi()
        .authLogin(
          loginRequest: api.LoginRequest(
            (b) => b
              ..login = login.trim()
              ..password = password
              ..client = _clientKind,
          ),
        );
    await _remember(response.data);
  }

  /// Saves the public profile. Only the fields given are sent. Throws on failure:
  /// `problemCode` is `handle_taken`, or `validation_error` for a value the API rejects.
  Future<void> updateProfile({
    String? displayName,
    String? handle,
    String? bio,
    String? defaultAvatar,
  }) async {
    final response = await ref
        .read(apiProvider)
        .getMeApi()
        .meUpdate(
          meUpdate: api.MeUpdate((b) {
            if (displayName != null) b.displayName = displayName.trim();
            if (handle != null) b.handle = normalizeHandle(handle);
            if (bio != null) b.bio = bio.trim();
            if (defaultAvatar != null) {
              b.defaultAvatar = api.DefaultAvatar.values.firstWhere(
                (a) => avatarKey(a) == defaultAvatar,
              );
            }
          }),
        );
    final me = response.data;
    if (me != null) state = AsyncData(Viewer.fromMe(me));
  }

  /// Saves who sees the viewer's activity in the feed. Throws on failure.
  Future<void> setActivityVisibility(ActivityVisibility visibility) async {
    state = AsyncData(await ref.read(activityRepositoryProvider).setVisibility(visibility));
  }

  /// Saves how quantities in recipes are shown. Throws on failure.
  Future<void> setUnits(Units units) async {
    state = AsyncData(await ref.read(unitsRepositoryProvider).set(units));
  }

  /// Sets the profile photo or the banner to an uploaded image, or removes it ([mediaId] null).
  Future<void> setPhoto(ProfilePhoto which, String? mediaId) async {
    final client = ref.read(apiProvider);
    // A raw request: the generated model leaves out null fields, and null is how a photo is
    // removed.
    final response = await client.dio.patch<Object>(
      '/v1/me',
      data: {
        switch (which) {
          ProfilePhoto.avatar => 'avatar_media_id',
          ProfilePhoto.banner => 'banner_media_id',
        }: mediaId,
      },
    );
    final me = client.serializers.deserialize(
      response.data,
      specifiedType: const FullType(api.Me),
    ) as api.Me?;
    if (me != null) state = AsyncData(Viewer.fromMe(me));
  }

  /// Throws when the current password is wrong (`invalid_password`) or the new one is refused.
  Future<void> changePassword(String current, String next) async {
    await ref
        .read(apiProvider)
        .getMeApi()
        .meChangePassword(
          changePasswordRequest: api.ChangePasswordRequest(
            (b) => b
              ..currentPassword = current
              ..newPassword = next,
          ),
        );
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

  /// Signs in (or signs up) with Google's account picker. Returns null when the person backs
  /// out of the picker, and otherwise whether the account is new. Throws
  /// [GoogleAuthUnavailable], or an API error for `problemCode`.
  Future<bool?> signInWithGoogle() async {
    final token = await ref.read(googleAuthProvider).signIn();
    if (token == null) return null;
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
    return response.data?.isNewUser ?? false;
  }

  Future<void> signOut() async {
    final store = ref.read(tokenStoreProvider);
    final tokens = await store.read();
    if (tokens != null) {
      // Stop pushes to this phone while the session can still say so.
      await ref.read(pushRegistrationProvider).forget();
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
