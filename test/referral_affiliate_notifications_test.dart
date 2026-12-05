import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/partner/partner_landing_view.dart';
import 'package:telegas/views/partner/referral_affiliate/notifications/referral_affiliate_notifications_view.dart';

void main() {
  testWidgets('affiliate home opens notifications and reflects read state', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PartnerLandingView()));

    await tester.tap(
      find.byKey(const Key('partner-option-referral-affiliate')),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('referral-affiliate-home-scroll')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good Morning, Jenny'), findsOneWidget);
    expect(find.byKey(const Key('affiliate-notifications')), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('affiliate-notifications'))).top,
      greaterThan(0),
    );
    expect(
      find.byKey(const Key('affiliate-notification-unread-count')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('affiliate-notifications')));
    await tester.pumpAndSettle();
    expect(find.byType(ReferralAffiliateNotificationsView), findsOneWidget);
    expect(
      find.byKey(const Key('affiliate-notification-item-referral-converted')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('affiliate-notifications-mark-all-read')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('You’re all caught up on referral activity.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('affiliate-notifications-back')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('affiliate-notification-unread-count')),
      findsNothing,
    );
  });
}
