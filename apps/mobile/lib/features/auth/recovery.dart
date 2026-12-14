import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';

/// The website's account recovery: a password reset link, and a fresh link to confirm the
/// email address. Both send mail and answer the same whether or not the account exists.
abstract class AuthRecovery {
  Future<void> forgotPassword(String email);
  Future<void> resendVerification();
}

final authRecoveryProvider = Provider<AuthRecovery>(
  (ref) => ApiAuthRecovery(ref.watch(apiProvider)),
);

class ApiAuthRecovery implements AuthRecovery {
  ApiAuthRecovery(this._client);
  final api.CrispaiApi _client;

  @override
  Future<void> forgotPassword(String email) async {
    await _client.getAuthApi().authForgotPassword(
      forgotPasswordRequest: api.ForgotPasswordRequest((b) => b..email = email.trim()),
    );
  }

  @override
  Future<void> resendVerification() async {
    await _client.getAuthApi().authResendVerification();
  }
}
