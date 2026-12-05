import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/partner/referral_affiliate/customers/referral_affiliate_add_customer_sheet.dart';
import 'package:telegas/views/partner/referral_affiliate/customers/referral_affiliate_customers_provider.dart';
import 'package:telegas/views/partner/referral_affiliate/customers/referral_affiliate_customers_view.dart';

void main() {
  testWidgets('customer form sheet shows requested fields and validates', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ReferralAffiliateCustomersProvider(),
        child: const MaterialApp(
          home: Scaffold(body: ReferralAffiliateCustomersView()),
        ),
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('affiliate-add-customer')));
    await tester.tap(find.byKey(const Key('affiliate-add-customer')));
    await tester.pumpAndSettle();

    expect(find.byType(ReferralAffiliateAddCustomerSheet), findsOneWidget);
    expect(find.text('Full name *'), findsOneWidget);
    expect(find.text('Email address *'), findsOneWidget);
    expect(find.text('Phone number *'), findsOneWidget);
    expect(find.text('Alternate phone'), findsOneWidget);
    expect(find.text('Customer type *'), findsOneWidget);
    expect(find.text('Affiliate / Partner'), findsOneWidget);
    expect(
      find.text('Manager - Hillcrest Estate (AFF-VSTWJ3)'),
      findsOneWidget,
    );
    expect(find.text('Address line 1 *'), findsOneWidget);
    expect(
      find.byKey(const Key('affiliate-add-customer-city')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('affiliate-add-customer-state')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('affiliate-add-customer-country')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('affiliate-add-customer-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Enter the customer name'), findsOneWidget);
    expect(find.text('Enter an email address'), findsOneWidget);
    expect(find.text('Enter a phone number'), findsOneWidget);
    expect(find.text('Select a city'), findsOneWidget);
    expect(find.text('Enter address line 1'), findsOneWidget);
    expect(find.text('Enter a pincode'), findsOneWidget);
    expect(find.byType(ReferralAffiliateAddCustomerSheet), findsOneWidget);
  });

  testWidgets('existing customer opens the same form prefilled for editing', (
    tester,
  ) async {
    final provider = ReferralAffiliateCustomersProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(body: ReferralAffiliateCustomersView()),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('affiliate-customer-tg-cus-1003')));
    await tester.pumpAndSettle();

    expect(find.text('Update Customer'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('affiliate-add-customer-name')),
          )
          .initialValue,
      'Akosua Frimpong',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('affiliate-add-customer-email')),
          )
          .initialValue,
      'akosua.frimpong@example.com',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('affiliate-add-customer-gender')),
          )
          .initialValue,
      'Female',
    );
    await tester.enterText(
      find.byKey(const Key('affiliate-add-customer-name')),
      'Akosua A. Frimpong',
    );
    await tester.tap(find.byKey(const Key('affiliate-add-customer-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Customer details updated.'), findsOneWidget);
    expect(find.text('Akosua A. Frimpong'), findsOneWidget);
    expect(
      provider.customers
          .firstWhere((customer) => customer.name == 'Akosua A. Frimpong')
          .assignedUnit,
      'Estate B14',
    );
  });
}
