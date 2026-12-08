import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AuthSessionStorage {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> delete();
}

class FlutterSecureAuthSessionStorage implements AuthSessionStorage {
  const FlutterSecureAuthSessionStorage({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  static const _sessionKey = 'authenticated_session';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _sessionKey);

  @override
  Future<void> write(String value) =>
      _storage.write(key: _sessionKey, value: value);

  @override
  Future<void> delete() => _storage.delete(key: _sessionKey);
}
