import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_add_customer_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_add_unit_view.dart';
import 'package:telegas/views/partner/partner_landing_view.dart';

void main() {
  testWidgets('Estate Partner Add Customer opens with fixed estate details', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PartnerLandingView()));

    await tester.tap(find.byKey(const Key('partner-option-estate-partner')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('estate-add-customer')));
    await tester.tap(find.byKey(const Key('estate-add-customer')));
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddCustomerView), findsOneWidget);
    expect(find.text('Cantonments Gardens'), findsOneWidget);
    expect(find.text('TG-EST-001 · Greater Accra'), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('estate-add-customer-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter the customer name'), findsOneWidget);
    expect(find.text('Enter an email address'), findsOneWidget);
    expect(find.text('Enter a phone number'), findsOneWidget);
    expect(find.text('Select a city'), findsOneWidget);
    expect(find.text('Select an affiliated partner'), findsNothing);

    await tester.tap(find.byKey(const Key('estate-add-customer-back')));
    await tester.pumpAndSettle();
    expect(find.text('Estate Partner'), findsOneWidget);
  });

  testWidgets('unit customer card opens update form in Estate Partner flow', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PartnerLandingView()));

    await tester.tap(find.byKey(const Key('partner-option-estate-partner')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-partner-menu-tab-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-card-estate-b14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estate-unit-action-customers')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('estate-unit-customer-card-estate-b14')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EstatePartnerAddUnitView), findsNothing);
    expect(find.byType(EstatePartnerAddCustomerView), findsOneWidget);
    expect(find.text('Update Customer'), findsOneWidget);
    expect(find.text('Cantonments Gardens'), findsOneWidget);
  });
}
