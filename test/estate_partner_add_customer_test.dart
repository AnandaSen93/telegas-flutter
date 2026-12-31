import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_add_customer_view.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_customers_api.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_api.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_add_unit_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_estates_api.dart';
import 'package:telegas/views/partner/partner_landing_view.dart';
import 'package:telegas/views/shared/auth/auth_session_provider.dart';

import 'support/fake_api_client.dart';

void main() {
  testWidgets('Estate Partner Add Customer uses the latest estate details', (
    tester,
  ) async {
    await _pumpEstatePartnerApp(tester);

    await tester.tap(find.byKey(const Key('partner-option-estate-partner')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('estate-add-customer')));
    await tester.tap(find.byKey(const Key('estate-add-customer')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddCustomerView), findsOneWidget);
    expect(find.text('Sunset Heights'), findsNWidgets(2));
    expect(find.text('EST-1050 · Greater Accra'), findsOneWidget);
    expect(
      tester
          .widget<DropdownButtonFormField<int>>(
            find.byKey(const Key('estate-add-customer-unit')),
          )
          .initialValue,
      52,
    );
    expect(
      find.byKey(const Key('estate-add-customer-affiliated-partner')),
      findsNothing,
    );
    expect(find.byKey(const Key('estate-add-customer-unit')), findsOneWidget);
    expect(find.byKey(const Key('estate-add-customer-city')), findsOneWidget);
    expect(find.byKey(const Key('estate-add-customer-region')), findsOneWidget);
    expect(
      find.byKey(const Key('estate-add-customer-country')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-city')),
          )
          .controller,
      isNotNull,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-region')),
          )
          .controller,
      isNotNull,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-country')),
          )
          .controller
          ?.text,
      'Ghana',
    );

    await tester.tap(find.byKey(const Key('estate-add-customer-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter the customer name'), findsOneWidget);
    expect(find.text('Enter an email address'), findsOneWidget);
    expect(find.text('Enter a phone number'), findsOneWidget);
    expect(find.text('Enter a city'), findsOneWidget);
    expect(find.text('Select an affiliated partner'), findsNothing);

    await tester.tap(find.byKey(const Key('estate-add-customer-back')));
    await tester.pumpAndSettle();
    expect(find.text('Estate Partner'), findsOneWidget);
  });

  testWidgets('add customer submits text location fields to the API', (
    tester,
  ) async {
    await _pumpEstatePartnerApp(tester);
    await tester.tap(find.byKey(const Key('partner-option-estate-partner')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('estate-add-customer')));
    await tester.tap(find.byKey(const Key('estate-add-customer')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('estate-add-customer-name')),
      'Ama Mensah',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-customer-email')),
      'ama@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-customer-phone')),
      '+233260001122',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-customer-address-line-1')),
      '12 Cantonments Road',
    );
    await tester.ensureVisible(
      find.byKey(const Key('estate-add-customer-city')),
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-customer-city')),
      'Accra',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-customer-region')),
      'Greater Accra',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-customer-pincode')),
      'GA-001',
    );
    await tester.ensureVisible(
      find.byKey(const Key('estate-add-customer-submit')),
    );
    await tester.tap(find.byKey(const Key('estate-add-customer-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddCustomerView), findsNothing);
  });

  testWidgets('unit customer card opens update form in Estate Partner flow', (
    tester,
  ) async {
    await _pumpEstatePartnerApp(tester);

    await tester.tap(find.byKey(const Key('partner-option-estate-partner')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-partner-menu-tab-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('estate-unit-customer-card-estate-b14-901')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddUnitView), findsNothing);
    expect(find.byType(EstatePartnerAddCustomerView), findsOneWidget);
    expect(find.text('Update Customer'), findsOneWidget);
    expect(find.text('Cantonments Gardens'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-name')),
          )
          .controller
          ?.text,
      'Ama Mensah',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-email')),
          )
          .controller
          ?.text,
      'ama@example.com',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-phone')),
          )
          .controller
          ?.text,
      '+233260001122',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-address-line-1')),
          )
          .controller
          ?.text,
      '12 Cantonments Road',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-address-line-2')),
          )
          .controller
          ?.text,
      'Flat 4',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-customer-city')),
          )
          .controller
          ?.text,
      'Accra',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('estate-add-customer-gender')),
          )
          .initialValue,
      'Female',
    );

    await tester.enterText(
      find.byKey(const Key('estate-add-customer-name')),
      'Ama Mensah Updated',
    );
    await tester.ensureVisible(
      find.byKey(const Key('estate-add-customer-submit')),
    );
    await tester.tap(find.byKey(const Key('estate-add-customer-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(EstatePartnerAddCustomerView), findsNothing);
    expect(find.text('Ama Mensah Updated'), findsOneWidget);
  });
}

Future<void> _pumpEstatePartnerApp(WidgetTester tester) async {
  final apiClient = createFakeApiClient();
  addTearDown(apiClient.close);
  final authSession = AuthSessionProvider()
    ..save(
      const LoginData(
        accessToken: 'test-access-token',
        tokenType: 'bearer',
        user: LoginUser(
          id: 485,
          name: 'Test Estate Manager',
          email: 'estate@example.com',
          phone: '+233200000000',
          userType: 'ESTATE_MANAGER',
          status: 'ACTIVE',
        ),
        affiliateProfile: null,
      ),
    );
  addTearDown(authSession.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<EstatePartnerHomeApi>(
          create: (_) => EstatePartnerHomeApi(apiClient),
        ),
        Provider<EstatePartnerEstatesApi>(
          create: (_) => EstatePartnerEstatesApi(apiClient),
        ),
        Provider<EstatePartnerCustomersApi>(
          create: (_) => EstatePartnerCustomersApi(apiClient),
        ),
        ChangeNotifierProvider<AuthSessionProvider>.value(value: authSession),
      ],
      child: const MaterialApp(home: PartnerLandingView()),
    ),
  );
}
