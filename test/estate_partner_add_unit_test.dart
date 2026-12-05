import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_add_customer_view.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_provider.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_view.dart';
import 'package:telegas/views/partner/estate/notifications/estate_partner_notifications_provider.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_unit_customer_card.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_unit_customers_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_add_unit_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_units_provider.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_units_view.dart';
import 'package:telegas/views/partner/estate/profile/estate_partner_profile_provider.dart';

void main() {
  testWidgets('home Add Estate opens the validated estate form', (
    tester,
  ) async {
    await tester.pumpWidget(
      Provider(
        create: (_) => const EstatePartnerHomeProvider(),
        child: ChangeNotifierProvider(
          create: (_) => EstatePartnerNotificationsProvider(),
          child: const MaterialApp(
            home: Scaffold(body: EstatePartnerHomeView()),
          ),
        ),
      ),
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

    await tester.tap(find.byKey(const Key('estate-add-unit-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an estate name'), findsOneWidget);
    expect(find.text('Enter a manager or contact person'), findsOneWidget);
    expect(find.text('Enter an address'), findsOneWidget);
    expect(find.text('Select a city'), findsOneWidget);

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

  testWidgets('Estates upload button opens the same Add Estate page', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EstatePartnerUnitsProvider(),
        child: const MaterialApp(
          home: Scaffold(body: EstatePartnerUnitsView()),
        ),
      ),
    );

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
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EstatePartnerUnitsProvider(),
        child: const MaterialApp(
          home: Scaffold(body: EstatePartnerUnitsView()),
        ),
      ),
    );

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
    expect(find.text('Estate B14'), findsOneWidget);
  });

  testWidgets('unit Customer List shows resident or a useful empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EstatePartnerProfileProvider(),
        child: ChangeNotifierProvider(
          create: (_) => EstatePartnerUnitsProvider(),
          child: const MaterialApp(
            home: Scaffold(body: EstatePartnerUnitsView()),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerUnitCustomersView), findsOneWidget);
    expect(find.byType(EstatePartnerUnitCustomerCard), findsOneWidget);
    expect(find.text('Ama Mensah'), findsOneWidget);

    await tester.tap(find.byKey(const Key('estate-unit-customers-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-card-estate-a04')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();

    expect(find.text('No customers assigned'), findsOneWidget);
    expect(
      find.text('No customer is currently assigned to Estate A04.'),
      findsOneWidget,
    );
  });

  testWidgets('customer card opens the same form prefilled for updating', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EstatePartnerProfileProvider(),
        child: ChangeNotifierProvider(
          create: (_) => EstatePartnerUnitsProvider(),
          child: const MaterialApp(
            home: Scaffold(body: EstatePartnerUnitsView()),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('estate-unit-customer-card-estate-b14')),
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
          .initialValue,
      'Ama Mensah',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('estate-add-customer-unit')),
          )
          .initialValue,
      'Estate B14',
    );
  });
}
