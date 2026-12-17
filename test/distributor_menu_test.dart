import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/initial_pages/login/login_api.dart';
import 'package:telegas/views/initial_pages/register/register_api.dart';
import 'package:telegas/views/initial_pages/otp_verification/otp_verification_api.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/shared/auth/auth_session_provider.dart';
import 'package:telegas/views/shared/profile/profile_api.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';
import 'package:telegas/views/distributor/menu/distributor_menu_provider.dart';
import 'package:telegas/views/distributor/menu/distributor_menu_view.dart';
import 'package:telegas/views/distributor/notifications/distributor_notifications_provider.dart';
import 'package:telegas/views/distributor/notifications/distributor_notifications_view.dart';
import 'package:telegas/views/distributor/jobs/distributor_jobs_view.dart';
import 'package:telegas/views/distributor/orders/distributor_order_assignment_sheet.dart';
import 'package:telegas/views/distributor/orders/distributor_orders_provider.dart';
import 'package:telegas/views/distributor/orders/distributor_orders_view.dart';
import 'package:telegas/views/distributor/profile/distributor_profile_provider.dart';
import 'package:telegas/views/distributor/profile/distributor_profile_view.dart';
import 'package:telegas/views/distributor/technicians/distributor_add_technician_sheet.dart';
import 'package:telegas/views/initial_pages/choose_app/choose_app_provider.dart';
import 'package:telegas/views/initial_pages/login/login_provider.dart';
import 'package:telegas/views/initial_pages/login/login_view.dart';
import 'support/fake_api_client.dart';

void main() {
  testWidgets('Distributor menu matches the requested navigation design', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LoginApi>(create: (_) => LoginApi(createFakeApiClient())),
          Provider<RegisterApi>(
            create: (_) => RegisterApi(createFakeApiClient()),
          ),
          Provider<OtpVerificationApi>(
            create: (_) => OtpVerificationApi(createFakeApiClient()),
          ),
          Provider<ProfileApi>(
            create: (_) => ProfileApi(createFakeApiClient()),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthSessionProvider()
              ..save(
                const LoginData(
                  accessToken: 'test-access-token',
                  tokenType: 'bearer',
                  user: LoginUser(
                    id: 2,
                    name: 'Test Distributor',
                    email: 'distributor@example.com',
                    phone: '+233200000000',
                    userType: 'DISTRIBUTOR',
                    status: 'ACTIVE',
                  ),
                  affiliateProfile: null,
                ),
              ),
          ),
          ChangeNotifierProvider(create: (_) => DistributorMenuProvider()),
          ChangeNotifierProvider(create: (_) => DistributorOrdersProvider()),
          ChangeNotifierProvider(create: (_) => DistributorProfileProvider()),
          ChangeNotifierProvider(
            create: (_) => DistributorNotificationsProvider(),
          ),
        ],
        child: const MaterialApp(home: DistributorMenuView()),
      ),
    );

    final scaffold = tester.widget<Scaffold>(
      find.byKey(const Key('distributor-menu')),
    );
    expect(scaffold.backgroundColor, const Color(0xFFFBF5E9));
    expect(
      tester.getSize(find.byKey(const Key('distributor-orders-today'))).height,
      82,
    );
    expect(
      tester.getSize(find.byKey(const Key('distributor-order-address'))).height,
      50,
    );
    expect(
      tester
          .widget<Text>(find.text('Cantonments Gardens · 4.2 km away'))
          .style
          ?.fontSize,
      12,
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Jobs'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.byKey(const Key('distributor-menu-tab-2')));
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byType(DistributorMenuView))
          .read<DistributorMenuProvider>()
          .selectedIndex,
      2,
    );
    await tester.tap(find.byKey(const Key('distributor-menu-tab-3')));
    await tester.pumpAndSettle();
    expect(find.byType(DistributorProfileView), findsOneWidget);
    expect(
      find.byKey(const Key('distributor-profile-summary')),
      findsOneWidget,
    );
    expect(find.text('Manage your distributor account.'), findsOneWidget);
  });

  testWidgets('Distributor home keeps its header fixed while content scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DistributorMenuProvider(),
        child: ChangeNotifierProvider(
          create: (_) => DistributorNotificationsProvider(),
          child: const MaterialApp(home: DistributorMenuView()),
        ),
      ),
    );

    expect(find.text('Incoming order'), findsOneWidget);
    expect(find.text('14.5 kg LPG Refill'), findsOneWidget);
    expect(find.text('High'), findsNothing);
    expect(find.text('Add Technician'), findsOneWidget);
    expect(find.text('Performance Today'), findsNothing);

    final header = find.byKey(const Key('distributor-home-sticky-header'));
    final initialHeaderTop = tester.getTopLeft(header).dy;
    await tester.drag(
      find.byKey(const Key('distributor-home-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();

    expect(header, findsOneWidget);
    expect(tester.getTopLeft(header).dy, initialHeaderTop);
  });

  testWidgets('Distributor notifications update filters and unread badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DistributorMenuProvider(),
        child: ChangeNotifierProvider(
          create: (_) => DistributorNotificationsProvider(),
          child: const MaterialApp(home: DistributorMenuView()),
        ),
      ),
    );

    expect(
      find.byKey(const Key('distributor-notification-count')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('distributor-notifications')));
    await tester.pumpAndSettle();

    expect(find.byType(DistributorNotificationsView), findsOneWidget);
    expect(find.text('New order request'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('distributor-notification-filter-unread')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('distributor-notification-item-new-order')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-notification-item-job-completed')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('distributor-notification-filter-read')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('distributor-notification-item-job-completed')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-notification-item-new-order')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('distributor-notification-filter-unread')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('distributor-notifications-mark-all-read')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No notifications'), findsOneWidget);
    expect(
      find.text('You’re all caught up on distributor updates.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('distributor-notifications-back')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('distributor-notification-count')),
      findsNothing,
    );
  });

  testWidgets(
    'Distributor profile notifications option opens notification page',
    (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<LoginApi>(create: (_) => LoginApi(createFakeApiClient())),
            Provider<RegisterApi>(
              create: (_) => RegisterApi(createFakeApiClient()),
            ),
            Provider<OtpVerificationApi>(
              create: (_) => OtpVerificationApi(createFakeApiClient()),
            ),
            Provider<ProfileApi>(
              create: (_) => ProfileApi(createFakeApiClient()),
            ),
            ChangeNotifierProvider(
              create: (_) => AuthSessionProvider()
                ..save(
                  const LoginData(
                    accessToken: 'test-access-token',
                    tokenType: 'bearer',
                    user: LoginUser(
                      id: 2,
                      name: 'Test Distributor',
                      email: 'distributor@example.com',
                      phone: '+233200000000',
                      userType: 'DISTRIBUTOR',
                      status: 'ACTIVE',
                    ),
                    affiliateProfile: null,
                  ),
                ),
            ),
            ChangeNotifierProvider(create: (_) => DistributorMenuProvider()),
            ChangeNotifierProvider(create: (_) => DistributorProfileProvider()),
            ChangeNotifierProvider(
              create: (_) => DistributorNotificationsProvider(),
            ),
          ],
          child: const MaterialApp(home: DistributorMenuView()),
        ),
      );

      await tester.tap(find.byKey(const Key('distributor-menu-tab-3')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('distributor-profile-option-notifications')),
      );
      await tester.tap(
        find.byKey(const Key('distributor-profile-option-notifications')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DistributorNotificationsView), findsOneWidget);
      expect(find.text('New order request'), findsOneWidget);
    },
  );

  testWidgets('Distributor Add Technician opens and validates the sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DistributorMenuProvider(),
        child: ChangeNotifierProvider(
          create: (_) => DistributorNotificationsProvider(),
          child: const MaterialApp(home: DistributorMenuView()),
        ),
      ),
    );

    await tester.ensureVisible(
      find.byKey(const Key('distributor-add-technician')),
    );
    await tester.tap(find.byKey(const Key('distributor-add-technician')));
    await tester.pumpAndSettle();

    expect(find.byType(DistributorAddTechnicianSheet), findsOneWidget);
    await tester.tap(find.byKey(const Key('distributor-technician-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(
      find.byKey(const Key('distributor-technician-address-line-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-technician-address-line-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-technician-address-city')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-technician-address-region')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-technician-address-pincode')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-technician-address-country')),
      findsOneWidget,
    );
  });

  testWidgets('Distributor home fits a compact phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DistributorMenuProvider(),
        child: ChangeNotifierProvider(
          create: (_) => DistributorNotificationsProvider(),
          child: const MaterialApp(home: DistributorMenuView()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('distributor-home-sticky-header')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-incoming-order-card')),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byKey(const Key('distributor-orders-today'))).height,
      70,
    );
    expect(
      tester
          .getSize(find.byKey(const Key('distributor-order-delivery-time')))
          .height,
      46,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Distributor Orders tab shows searchable order cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DistributorMenuProvider(),
        child: ChangeNotifierProvider(
          create: (_) => DistributorOrdersProvider(),
          child: ChangeNotifierProvider(
            create: (_) => DistributorNotificationsProvider(),
            child: const MaterialApp(home: DistributorMenuView()),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('distributor-menu-tab-1')));
    await tester.pumpAndSettle();

    expect(find.byType(DistributorOrdersView), findsOneWidget);
    expect(find.byKey(const Key('distributor-orders-list')), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('On the way'), findsOneWidget);
    expect(find.text('TG-ORD-1048'), findsOneWidget);
    expect(find.text('TG-ORD-1047'), findsOneWidget);
    expect(find.text('TG-ORD-1046'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('TG-ORD-1045'), findsNothing);
    expect(
      tester
          .getSize(find.byKey(const Key('distributor-order-tg-ord-1048')))
          .height,
      84,
    );

    await tester.enterText(
      find.byKey(const Key('distributor-orders-search')),
      'Kwame',
    );
    await tester.pumpAndSettle();
    expect(find.text('TG-ORD-1047'), findsOneWidget);
    expect(find.text('TG-ORD-1048'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('distributor-orders-search')),
      'unknown',
    );
    await tester.pumpAndSettle();
    expect(find.text('No orders match your search.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('distributor-orders-search')),
      'Ama',
    );
    await tester.pumpAndSettle();
    expect(find.text('TG-ORD-1048'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('distributor-orders-search')),
      '',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('distributor-menu-tab-2')));
    await tester.pumpAndSettle();
    expect(find.byType(DistributorJobsView), findsOneWidget);
    expect(find.byKey(const Key('distributor-jobs-list')), findsOneWidget);
    expect(
      find.byKey(const Key('distributor-job-tg-ord-1045')),
      findsOneWidget,
    );
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('TG-ORD-1048'), findsNothing);

    await tester.tap(find.byKey(const Key('distributor-menu-tab-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('distributor-order-tg-ord-1048')));
    await tester.pumpAndSettle();
    expect(find.byType(DistributorOrderAssignmentSheet), findsOneWidget);
    expect(find.text('TG-ORD-1048'), findsNWidgets(2));
    expect(find.text('Ama Mensah'), findsOneWidget);
  });

  testWidgets('Accepting the home order opens the assignment sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DistributorMenuProvider(),
        child: ChangeNotifierProvider(
          create: (_) => DistributorOrdersProvider(),
          child: ChangeNotifierProvider(
            create: (_) => DistributorNotificationsProvider(),
            child: const MaterialApp(home: DistributorMenuView()),
          ),
        ),
      ),
    );

    await tester.ensureVisible(
      find.byKey(const Key('distributor-order-accept')),
    );
    await tester.tap(find.byKey(const Key('distributor-order-accept')));
    await tester.pumpAndSettle();

    expect(find.byType(DistributorOrderAssignmentSheet), findsOneWidget);
    expect(find.text('DISTRIBUTOR'), findsOneWidget);
    expect(find.text('Ama Mensah'), findsOneWidget);
    expect(find.byKey(const Key('distributor-order-schedule')), findsOneWidget);
    expect(
      find.byKey(const Key('distributor-order-technician')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('distributor-order-dispatch-instructions')),
      findsOneWidget,
    );
    expect(find.text('Payment confirmed'), findsOneWidget);
    expect(find.text('Customer Notified on Save'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('distributor-order-schedule-and-assign')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DistributorOrderAssignmentSheet), findsNothing);
    expect(find.text('Order assignment is not connected yet.'), findsOneWidget);
  });

  testWidgets('Distributor login opens the Distributor menu', (tester) async {
    final chooseApp = ChooseAppProvider()
      ..selectApp(ChooseAppProvider.distributorApp);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LoginApi>(create: (_) => LoginApi(createFakeApiClient())),
          Provider<RegisterApi>(
            create: (_) => RegisterApi(createFakeApiClient()),
          ),
          Provider<OtpVerificationApi>(
            create: (_) => OtpVerificationApi(createFakeApiClient()),
          ),
          Provider<ProfileApi>(
            create: (_) => ProfileApi(createFakeApiClient()),
          ),
          ChangeNotifierProvider(create: (_) => AuthSessionProvider()),
          ChangeNotifierProvider.value(value: chooseApp),
          ChangeNotifierProvider(create: (_) => LoginProvider()),
        ],
        child: const MaterialApp(home: LoginView()),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'distributor@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'ValidPass123',
    );
    await tester.ensureVisible(find.text('Log in securely'));
    await tester.tap(find.text('Log in securely'));
    await tester.pumpAndSettle();

    expect(find.byType(DistributorMenuView), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Jobs'), findsOneWidget);
  });
}
