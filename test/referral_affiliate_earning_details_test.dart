import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/partner/referral_affiliate/earnings/referral_affiliate_earnings_provider.dart';
import 'package:telegas/views/partner/referral_affiliate/earnings/referral_affiliate_earnings_view.dart';

void main() {
  testWidgets('tapping an earning opens its details sheet', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ReferralAffiliateEarningsProvider(),
        child: const MaterialApp(
          home: Scaffold(body: ReferralAffiliateEarningsView()),
        ),
      ),
    );

    final firstEarning = find.byKey(
      const Key('affiliate-earning-TG-COM-1048-0'),
    );
    await tester.ensureVisible(firstEarning);
    await tester.tap(firstEarning);
    await tester.pumpAndSettle();

    expect(find.text('Earning Details'), findsOneWidget);
    expect(find.text('GH¢180.00'), findsOneWidget);
    expect(find.text('Abena Koomson'), findsOneWidget);
    expect(find.text('TG-CUS-1007'), findsOneWidget);
    expect(find.text('TG-COM-1048'), findsOneWidget);
    expect(find.text('22 Sep 2026'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);

    await tester.tap(find.byKey(const Key('affiliate-earning-details-close')));
    await tester.pumpAndSettle();
    expect(find.text('Earnings'), findsOneWidget);
  });
}
