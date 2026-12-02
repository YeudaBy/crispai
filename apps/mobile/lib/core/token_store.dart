import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Access and refresh tokens, plus a copy of the signed-in profile so the app can start
/// signed in without a network. Stored only in the platform keychain/keystore, never logged.
/// [clear] removes all of it.
abstract class TokenStore {
  Future<({String access, String refresh})?> read();
  Future<void> write({required String access, required String refresh});

  /// The profile from the last successful `/v1/me` (JSON), if any.
  Future<String?> readProfile();
  Future<void> writeProfile(String json);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _accessKey = 'crispai.access_token';
  static const _refreshKey = 'crispai.refresh_token';
  static const _profileKey = 'crispai.profile';

  @override
  Future<({String access, String refresh})?> read() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    return (access: access, refresh: refresh);
  }

  @override
  Future<void> write({required String access, required String refresh}) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  @override
  Future<String?> readProfile() => _storage.read(key: _profileKey);

  @override
  Future<void> writeProfile(String json) => _storage.write(key: _profileKey, value: json);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _profileKey);
  }
}

/// For tests and previews.
class MemoryTokenStore implements TokenStore {
  ({String access, String refresh})? _tokens;
  String? _profile;

  @override
  Future<String?> readProfile() async => _profile;

  @override
  Future<void> writeProfile(String json) async => _profile = json;

  @override
  Future<({String access, String refresh})?> read() async => _tokens;

  @override
  Future<void> write({required String access, required String refresh}) async =>
      _tokens = (access: access, refresh: refresh);

  @override
  Future<void> clear() async {
    _tokens = null;
    _profile = null;
  }
}
