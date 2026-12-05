import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/partner/estate/notifications/estate_partner_notifications_view.dart';
import 'package:telegas/views/partner/partner_landing_view.dart';

void main() {
  testWidgets(
    'Estate Partner home opens themed notifications and tracks reads',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PartnerLandingView()));

      await tester.tap(find.byKey(const Key('partner-option-estate-partner')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('estate-notification-unread-count')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('estate-notifications')));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerNotificationsView), findsOneWidget);
      expect(find.text('New customer added'), findsOneWidget);
      expect(
        find.byKey(const Key('estate-notification-filter-all')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('estate-notification-filter-unread')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('estate-notification-filter-unread')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('estate-notification-item-unit-connection')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('estate-notifications-mark-all-read')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('You’re all caught up on estate updates.'),
        findsOneWidget,
      );
      expect(find.text('No notifications'), findsOneWidget);

      await tester.tap(find.byKey(const Key('estate-notifications-back')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('estate-notification-unread-count')),
        findsNothing,
      );
    },
  );
}
