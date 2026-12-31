import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_api.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_add_customer_view.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_customers_api.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_provider.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_view.dart';
import 'package:telegas/views/partner/estate/notifications/estate_partner_notifications_provider.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_unit_customer_card.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_unit_customers_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_add_unit_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_estates_api.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_units_provider.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_units_view.dart';
import 'package:telegas/views/partner/estate/profile/estate_partner_profile_provider.dart';
import 'package:telegas/views/shared/auth/auth_session_provider.dart';
import 'support/fake_api_client.dart';

void main() {
  testWidgets('home Add Estate opens the validated estate form', (
    tester,
  ) async {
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
          ChangeNotifierProvider(create: (_) => EstatePartnerHomeProvider()),
          ChangeNotifierProvider(create: (_) => EstatePartnerUnitsProvider()),
          ChangeNotifierProvider<AuthSessionProvider>.value(value: authSession),
          ChangeNotifierProvider(
            create: (_) => EstatePartnerNotificationsProvider(),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: EstatePartnerHomeView())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sunset Heights'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('estate-housing-units')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('estate-add-unit')));
    await tester.tap(find.byKey(const Key('estate-add-unit')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddUnitView), findsOneWidget);
    expect(
      find.byKey(const Key('estate-add-unit-estate-name')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('estate-add-unit-contact-email')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('estate-add-unit-city')), findsOneWidget);
    expect(find.byKey(const Key('estate-add-unit-region')), findsOneWidget);
    expect(find.byKey(const Key('estate-add-unit-country')), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);

    await tester.tap(find.byKey(const Key('estate-add-unit-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an estate name'), findsOneWidget);
    expect(find.text('Enter a manager or contact person'), findsOneWidget);
    expect(find.text('Enter an address'), findsOneWidget);
    expect(find.text('Enter a city'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('estate-add-unit-contact-email')),
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-unit-contact-email')),
      'not-an-email',
    );
    await tester.tap(find.byKey(const Key('estate-add-unit-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
  });

  testWidgets('adding an estate returns to and refreshes the current list', (
    tester,
  ) async {
    await _pumpUnitsView(tester);
    await tester.ensureVisible(
      find.byKey(const Key('estate-upload-housing-units')),
    );
    await tester.tap(find.byKey(const Key('estate-upload-housing-units')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('estate-add-unit-estate-name')),
      'Estate New',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-unit-manager')),
      'Kwame Mensah',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-unit-address')),
      '12 Cantonments Road',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-unit-city')),
      'Accra',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-unit-region')),
      'Greater Accra',
    );
    await tester.enterText(
      find.byKey(const Key('estate-add-unit-postal-code')),
      '',
    );
    await tester.ensureVisible(find.byKey(const Key('estate-add-unit-submit')));
    await tester.tap(find.byKey(const Key('estate-add-unit-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddUnitView), findsNothing);
    expect(find.text('Estate New'), findsOneWidget);
  });

  testWidgets('Estates upload button opens the same Add Estate page', (
    tester,
  ) async {
    await _pumpUnitsView(tester);

    await tester.ensureVisible(
      find.byKey(const Key('estate-upload-housing-units')),
    );
    await tester.tap(find.byKey(const Key('estate-upload-housing-units')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddUnitView), findsOneWidget);
    expect(find.text('Add Estate'), findsNWidgets(2));
  });

  testWidgets('unit Edit action opens the update form for that unit', (
    tester,
  ) async {
    await _pumpUnitsView(tester);

    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-edit')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddUnitView), findsOneWidget);
    expect(find.text('Update Estate'), findsNWidgets(2));
    expect(
      find.byKey(const Key('estate-add-unit-current-unit')),
      findsOneWidget,
    );
    expect(find.text('Estate B14'), findsNWidgets(2));
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-estate-name')),
          )
          .controller
          ?.text,
      'Estate B14',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-estate-code')),
          )
          .controller
          ?.text,
      'EST-B14',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-manager')),
          )
          .controller
          ?.text,
      'Ama Mensah',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-contact-phone')),
          )
          .controller
          ?.text,
      '+233260001122',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-contact-email')),
          )
          .controller
          ?.text,
      'ama@example.com',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-address')),
          )
          .controller
          ?.text,
      'Cantonments Road',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('estate-add-unit-city')))
          .controller
          ?.text,
      'Accra',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-region')),
          )
          .controller
          ?.text,
      'Greater Accra',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-postal-code')),
          )
          .controller
          ?.text,
      'GA-001',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('estate-add-unit-country')),
          )
          .controller
          ?.text,
      'Ghana',
    );

    await tester.enterText(
      find.byKey(const Key('estate-add-unit-estate-name')),
      'Estate B14 Updated',
    );
    await tester.ensureVisible(find.byKey(const Key('estate-add-unit-submit')));
    await tester.tap(find.byKey(const Key('estate-add-unit-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(EstatePartnerAddUnitView), findsNothing);
    expect(find.text('Estate B14 Updated'), findsOneWidget);
  });

  testWidgets('zero-customer estates offer delete instead of customer list', (
    tester,
  ) async {
    await _pumpUnitsView(tester);

    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerUnitCustomersView), findsOneWidget);
    expect(find.byType(EstatePartnerUnitCustomerCard), findsOneWidget);
    expect(find.text('Ama Mensah'), findsOneWidget);
    expect(find.textContaining('+233260001122'), findsOneWidget);
    expect(find.textContaining('ama@example.com'), findsOneWidget);

    await tester.tap(find.byKey(const Key('estate-unit-customers-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-card-estate-a04')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('estate-unit-action-customers')), findsNothing);
    expect(find.byKey(const Key('estate-unit-action-delete')), findsOneWidget);
    await tester.tap(find.byKey(const Key('estate-unit-action-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Estate deletion is not connected yet.'), findsOneWidget);
  });

  testWidgets('customer card opens the same form prefilled for updating', (
    tester,
  ) async {
    await _pumpUnitsView(tester);

    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('estate-unit-customer-card-estate-b14-901')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddCustomerView), findsOneWidget);
    expect(find.text('Update Customer'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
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
          .widget<DropdownButtonFormField<int>>(
            find.byKey(const Key('estate-add-customer-unit')),
          )
          .initialValue,
      14,
    );
  });
}

Future<void> _pumpUnitsView(WidgetTester tester) async {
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
        Provider<EstatePartnerEstatesApi>(
          create: (_) => EstatePartnerEstatesApi(apiClient),
        ),
        Provider<EstatePartnerCustomersApi>(
          create: (_) => EstatePartnerCustomersApi(apiClient),
        ),
        ChangeNotifierProvider(create: (_) => EstatePartnerProfileProvider()),
        ChangeNotifierProvider<AuthSessionProvider>.value(value: authSession),
      ],
      child: MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => EstatePartnerUnitsProvider(),
          child: const Scaffold(body: EstatePartnerUnitsView()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
