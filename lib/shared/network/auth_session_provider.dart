import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'auth_session_storage.dart';
import 'login_response.dart';

class AuthSessionProvider extends ChangeNotifier {
  AuthSessionProvider({AuthSessionStorage? storage}) : _storage = storage;

  final AuthSessionStorage? _storage;
  LoginData? _session;
  bool _isRestoring = false;
  String? _restoreError;

  LoginData? get session => _session;
  LoginUser? get user => _session?.user;
  String? get accessToken => _session?.accessToken;
  bool get isAuthenticated => _session != null;
  bool get isRestoring => _isRestoring;
  String? get restoreError => _restoreError;

  Future<void> restore() async {
    if (_isRestoring) return;
    _isRestoring = true;
    _restoreError = null;
    try {
      final value = await _storage?.read();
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
      _restoreError = 'Unable to restore your saved login. Please try again.';
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<void> save(LoginData session) {
    if (_storage == null) {
      _setSession(session);
      return Future<void>.value();
    }
    return _savePersisted(session);
  }

  Future<void> _savePersisted(LoginData session) async {
    await _writeSession(session);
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
    await _writeSession(updatedSession);
    _session = updatedSession;
    notifyListeners();
  }

  Future<void> clear() async {
    try {
      await _storage?.delete();
    } on Exception {
      throw const AuthSessionStorageException(
        'Unable to securely clear the saved login. Please try again.',
      );
    }
    if (_session == null) return;
    _session = null;
    notifyListeners();
  }

  Future<void> _writeSession(LoginData session) async {
    try {
      await _storage?.write(jsonEncode(session.toJson()));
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
