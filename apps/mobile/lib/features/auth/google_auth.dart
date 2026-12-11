import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config.dart';

/// A Google ID token for `POST /v1/auth/oauth/google`, with the nonce it was issued for.
typedef GoogleIdToken = ({String idToken, String nonce});

/// Google's sign-in can't run here (missing or wrong OAuth client, no account picker).
class GoogleAuthUnavailable implements Exception {
  const GoogleAuthUnavailable();
}

/// The account picker closed without a token. Android reports a wrong app signature (an
/// unregistered SHA-1) the same way as backing out, so the screen always says so.
class GoogleSignInIncomplete implements Exception {
  const GoogleSignInIncomplete();
}

/// Google's native account picker. Swapped for a fake in tests.
abstract interface class GoogleAuth {
  /// Whether to offer "Continue with Google" on this platform.
  bool get supported;

  /// Shows the account picker. Returns null when the person backs out.
  /// Throws [GoogleAuthUnavailable] when sign-in is misconfigured on this build.
  Future<GoogleIdToken?> signIn();

  /// Forgets the chosen account, so the next sign-in shows the picker again.
  Future<void> signOut();
}

final googleAuthProvider = Provider<GoogleAuth>((ref) => PluginGoogleAuth());

class PluginGoogleAuth implements GoogleAuth {
  // The plugin may be initialized only once per process, and the nonce is fixed at that point.
  static Future<void>? _ready;
  static final String _nonce = _randomNonce();

  static String _randomNonce() {
    final random = Random.secure();
    return base64UrlEncode([for (var i = 0; i < 24; i++) random.nextInt(256)]);
  }

  Future<void> _init() => _ready ??= GoogleSignIn.instance.initialize(
    serverClientId: AppConfig.googleServerClientId,
    nonce: _nonce,
  );

  // iOS needs its own OAuth client and URL scheme first; until then the button is Android-only.
  @override
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<GoogleIdToken?> signIn() async {
    try {
      await _init();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const GoogleAuthUnavailable();
      return (idToken: idToken, nonce: _nonce);
    } on GoogleSignInException catch (error) {
      debugPrint('Google sign-in: ${error.code.name} ${error.description ?? ''}');
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          throw const GoogleSignInIncomplete();
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
        case GoogleSignInExceptionCode.uiUnavailable:
          throw const GoogleAuthUnavailable();
        default:
          rethrow;
      }
    }
  }

  @override
  Future<void> signOut() async {
    if (_ready == null) return; // never signed in with Google in this run
    await _ready;
    await GoogleSignIn.instance.signOut();
  }
}
