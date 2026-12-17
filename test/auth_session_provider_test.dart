import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/shared/auth/auth_session_provider.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';

import 'support/fake_secure_storage.dart';

const _testSession = LoginData(
  accessToken: 'persisted-token',
  tokenType: 'bearer',
  user: LoginUser(
    id: 21,
    name: 'Test User',
    email: 'test@example.com',
    phone: '+233200000000',
    userType: 'CUSTOMER',
    status: 'ACTIVE',
  ),
  affiliateProfile: null,
);

void main() {
  test('restores saved login and removes it when cleared', () async {
    final storage = FakeSecureStorage();
    final provider = AuthSessionProvider(storage: storage);
    await provider.save(_testSession);

    final restored = AuthSessionProvider(storage: storage);
    await restored.restore();

    expect(restored.isAuthenticated, isTrue);
    expect(restored.accessToken, 'persisted-token');
    expect(restored.user?.email, 'test@example.com');

    await restored.updateCoreProfile(
      name: 'Updated User',
      phone: '+233211111111',
    );
    final updated = AuthSessionProvider(storage: storage);
    await updated.restore();
    expect(updated.user?.name, 'Updated User');
    expect(updated.user?.phone, '+233211111111');

    await updated.clear();
    final afterLogout = AuthSessionProvider(storage: storage);
    await afterLogout.restore();
    expect(afterLogout.isAuthenticated, isFalse);
  });
}
