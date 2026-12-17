import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../initial_pages/login/login_response.dart';
import '../storage/secure_storage.dart';
import '../storage/storage_keys.dart';

class AuthSessionProvider extends ChangeNotifier {
  AuthSessionProvider({SecureStorage? storage}) : _storage = storage;

  final SecureStorage? _storage;
  LoginData? _session;
  bool _isRestoring = false;
  String? _restoreError;
  int _sessionGeneration = 0;

  LoginData? get session => _session;
  LoginUser? get user => _session?.user;
  String? get accessToken => _session?.accessToken;
  bool get isAuthenticated => _session != null;
  bool get isRestoring => _isRestoring;
  String? get restoreError => _restoreError;

  // Reads any app-wide value stored under a centralized key.
  Future<String?> readStoredValue(String key) async {
    return _storage == null ? null : await _storage.read(key);
  }

  // Writes any app-wide string value under a centralized key.
  Future<void> writeStoredValue(String key, String value) async {
    try {
      await _storage?.write(key, value);
    } on Exception {
      throw const AuthSessionStorageException(
        'Unable to securely save app data. Please try again.',
      );
    }
  }

  // Reads a JSON object stored under a centralized key.
  Future<Map<String, Object?>?> readStoredJson(String key) async {
    final value = await readStoredValue(key);
    if (value == null || value.trim().isEmpty) return null;
    final decoded = jsonDecode(value);
    if (decoded is! Map) {
      throw const FormatException('The stored app data is not a JSON object.');
    }
    return Map<String, Object?>.from(decoded);
  }

  // Writes a JSON object under a centralized key.
  Future<void> writeStoredJson(String key, Map<String, Object?> value) =>
      writeStoredValue(key, jsonEncode(value));

  // Deletes any app-wide value stored under a centralized key.
  Future<void> deleteStoredValue(String key) async {
    try {
      await _storage?.delete(key);
    } on Exception {
      throw const AuthSessionStorageException(
        'Unable to securely remove app data. Please try again.',
      );
    }
  }

  Future<void> restore() async {
    if (_isRestoring) return;
    final sessionGeneration = _sessionGeneration;
    _isRestoring = true;
    _restoreError = null;
    try {
      final value = await _storage?.read(StorageKeys.authenticatedSession);
      if (sessionGeneration != _sessionGeneration) return;
      if (value != null && value.trim().isNotEmpty) {
        final decoded = jsonDecode(value);
        if (decoded is! Map) {
          throw const FormatException(
            'The saved login session is not a JSON object.',
          );
        }
        _session = LoginData.fromJson(Map<String, Object?>.from(decoded));
      }
    } on Exception {
      if (sessionGeneration == _sessionGeneration) {
        _restoreError = 'Unable to restore your saved login. Please try again.';
      }
    } finally {
      if (sessionGeneration == _sessionGeneration) {
        _isRestoring = false;
        notifyListeners();
      }
    }
  }

  Future<void> save(LoginData session) {
    final sessionGeneration = ++_sessionGeneration;
    _isRestoring = false;
    if (_storage == null) {
      _setSession(session);
      return Future<void>.value();
    }
    return _savePersisted(session, sessionGeneration);
  }

  Future<void> _savePersisted(LoginData session, int sessionGeneration) async {
    await _writeSession(session);
    if (sessionGeneration != _sessionGeneration) return;
    _setSession(session);
  }

  void _setSession(LoginData session) {
    _session = session;
    _restoreError = null;
    notifyListeners();
  }

  Future<void> updateCoreProfile({
    required String name,
    required String phone,
  }) async {
    final current = _session;
    if (current == null) return;
    final updatedSession = LoginData(
      accessToken: current.accessToken,
      tokenType: current.tokenType,
      user: LoginUser(
        id: current.user.id,
        name: name,
        email: current.user.email,
        phone: phone,
        userType: current.user.userType,
        status: current.user.status,
      ),
      affiliateProfile: current.affiliateProfile,
    );
    if (_storage == null) {
      _session = updatedSession;
      notifyListeners();
      return;
    }
    final sessionGeneration = _sessionGeneration;
    await _writeSession(updatedSession);
    if (sessionGeneration != _sessionGeneration) return;
    _session = updatedSession;
    notifyListeners();
  }

  Future<void> clear() async {
    _sessionGeneration++;
    final hadSession = _session != null;
    final wasRestoring = _isRestoring;
    _session = null;
    _isRestoring = false;
    _restoreError = null;
    if (hadSession || wasRestoring) {
      notifyListeners();
    }

    try {
      await _storage?.delete(StorageKeys.authenticatedSession);
    } on Exception {
      throw const AuthSessionStorageException(
        'Unable to securely clear the saved login. Please try again.',
      );
    }
  }

  Future<void> _writeSession(LoginData session) async {
    try {
      await _storage?.write(
        StorageKeys.authenticatedSession,
        jsonEncode(session.toJson()),
      );
    } on Exception {
      throw const AuthSessionStorageException(
        'Unable to securely save your login. Please try again.',
      );
    }
  }
}

class AuthSessionStorageException implements Exception {
  const AuthSessionStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}
