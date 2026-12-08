import 'package:flutter/foundation.dart';

import 'login_response.dart';

class AuthSessionProvider extends ChangeNotifier {
  LoginData? _session;

  LoginData? get session => _session;
  LoginUser? get user => _session?.user;
  String? get accessToken => _session?.accessToken;
  bool get isAuthenticated => _session != null;

  void save(LoginData session) {
    _session = session;
    notifyListeners();
  }

  void updateCoreProfile({required String name, required String phone}) {
    final current = _session;
    if (current == null) return;
    _session = LoginData(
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
    notifyListeners();
  }

  void clear() {
    if (_session == null) {
      return;
    }
    _session = null;
    notifyListeners();
  }
}
