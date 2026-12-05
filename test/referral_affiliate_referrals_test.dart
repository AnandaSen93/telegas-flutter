import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/partner/partner_landing_view.dart';
import 'package:telegas/views/partner/referral_affiliate/referrals/referral_affiliate_referrals_view.dart';

void main() {
  testWidgets('home View all opens the referral list and back returns home', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PartnerLandingView()));

    await tester.tap(
      find.byKey(const Key('partner-option-referral-affiliate')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('affiliate-referrals-view-all')),
    );
    await tester.tap(find.byKey(const Key('affiliate-referrals-view-all')));
    await tester.pumpAndSettle();

    expect(find.byType(ReferralAffiliateReferralsView), findsOneWidget);
    expect(find.text('All Referrals'), findsOneWidget);
    expect(find.byKey(const Key('affiliate-referrals-list')), findsOneWidget);
    expect(
      find.byKey(const Key('affiliate-referral-tg-cus-1003')),
      findsOneWidget,
    );
    expect(find.text('GH¢ 180.00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('affiliate-referrals-back')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('affiliate-referrals-view-all')),
      findsOneWidget,
    );
  });
}
