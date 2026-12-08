import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/main.dart';
import 'package:telegas/shared/network/login_response.dart';
import 'package:telegas/views/customer/menu/menu_view.dart';

import 'support/fake_api_client.dart';
import 'support/fake_auth_session_storage.dart';

void main() {
  testWidgets('restores the authenticated home after app restart', (
    tester,
  ) async {
    final storage = FakeAuthSessionStorage()
      ..value = jsonEncode(
        const LoginData(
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
        ).toJson(),
      );

    await tester.pumpWidget(
      MyApp(apiClient: createFakeApiClient(), authSessionStorage: storage),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(MenuView), findsOneWidget);
  });
}
