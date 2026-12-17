import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/main.dart';
import 'package:telegas/views/initial_pages/splash/authenticated_home.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';
import 'package:telegas/views/customer/menu/menu_view.dart';
import 'package:telegas/views/partner/estate/menu/estate_partner_menu_view.dart';
import 'package:telegas/views/partner/partner_landing_view.dart';
import 'package:telegas/views/partner/referral_affiliate/menu/referral_affiliate_menu_view.dart';

import 'support/fake_api_client.dart';
import 'support/fake_secure_storage.dart';
import 'package:telegas/views/shared/storage/storage_keys.dart';

void main() {
  testWidgets('affiliate login opens its app without partner selection', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: authenticatedHomeFor(_session('AFFILIATE'))!),
    );

    expect(find.byType(ReferralAffiliateMenuView), findsOneWidget);
    expect(find.byType(PartnerLandingView), findsNothing);
  });

  testWidgets('estate manager login opens its app without partner selection', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: authenticatedHomeFor(_session('ESTATE_MANAGER'))!),
    );

    expect(find.byType(EstatePartnerMenuView), findsOneWidget);
    expect(find.byType(PartnerLandingView), findsNothing);
  });

  testWidgets('restores the authenticated home after app restart', (
    tester,
  ) async {
    final storage = FakeSecureStorage()
      ..values[StorageKeys.authenticatedSession] = jsonEncode(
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

LoginData _session(String userType) => LoginData(
  accessToken: 'test-token',
  tokenType: 'bearer',
  user: LoginUser(
    id: 21,
    name: 'Test User',
    email: 'test@example.com',
    phone: '+233200000000',
    userType: userType,
    status: 'ACTIVE',
  ),
  affiliateProfile: null,
);
