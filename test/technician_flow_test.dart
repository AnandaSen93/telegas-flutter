import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/initial_pages/login/login_api.dart';
import 'package:telegas/views/initial_pages/register/register_api.dart';
import 'package:telegas/views/initial_pages/otp_verification/otp_verification_api.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/shared/auth/auth_session_provider.dart';
import 'package:telegas/views/shared/profile/profile_api.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';
import 'package:telegas/views/initial_pages/choose_app/choose_app_provider.dart';
import 'package:telegas/views/initial_pages/login/login_provider.dart';
import 'package:telegas/views/initial_pages/login/login_view.dart';
import 'package:telegas/views/technician/history/technician_history_view.dart';
import 'package:telegas/views/technician/history/technician_history_api.dart';
import 'package:telegas/views/technician/home/technician_home_api.dart';
import 'package:telegas/views/technician/home/technician_home_provider.dart';
import 'package:telegas/views/technician/home/technician_home_view.dart';
import 'package:telegas/views/technician/jobs/technician_jobs_provider.dart';
import 'package:telegas/views/technician/jobs/technician_jobs_view.dart';
import 'package:telegas/views/technician/jobs/technician_orders_api.dart';
import 'package:telegas/views/technician/menu/technician_menu_provider.dart';
import 'package:telegas/views/technician/menu/technician_menu_view.dart';
import 'package:telegas/views/technician/notifications/technician_notifications_provider.dart';
import 'package:telegas/views/technician/notifications/technician_notifications_view.dart';
import 'package:telegas/views/technician/profile/technician_profile_view.dart';
import 'package:telegas/views/technician/profile/technician_profile_provider.dart';
import 'support/fake_api_client.dart';

Widget _technicianApp() {
  final apiClient = createFakeApiClient();
  return MultiProvider(
    providers: [
      Provider<LoginApi>(create: (_) => LoginApi(apiClient)),
      Provider<RegisterApi>(create: (_) => RegisterApi(apiClient)),
      Provider<OtpVerificationApi>(
        create: (_) => OtpVerificationApi(apiClient),
      ),
      Provider<ProfileApi>(create: (_) => ProfileApi(apiClient)),
      Provider<TechnicianHomeApi>(create: (_) => TechnicianHomeApi(apiClient)),
      Provider<TechnicianOrdersApi>(
        create: (_) => TechnicianOrdersApi(apiClient),
      ),
      Provider<TechnicianHistoryApi>(
        create: (_) => TechnicianHistoryApi(apiClient),
      ),
      ChangeNotifierProvider(
        create: (_) => AuthSessionProvider()
          ..save(
            const LoginData(
              accessToken: 'test-access-token',
              tokenType: 'bearer',
              user: LoginUser(
                id: 1,
                name: 'Test User',
                email: 'technician@example.com',
                phone: '+233200000000',
                userType: 'TECHNICIAN',
                status: 'ACTIVE',
              ),
              affiliateProfile: null,
            ),
          ),
      ),
      ChangeNotifierProvider(create: (_) => TechnicianMenuProvider()),
      ChangeNotifierProvider(create: (_) => TechnicianHomeProvider()),
      ChangeNotifierProvider(create: (_) => TechnicianJobsProvider()),
      ChangeNotifierProvider(create: (_) => TechnicianProfileProvider()),
      ChangeNotifierProvider(create: (_) => TechnicianNotificationsProvider()),
    ],
    child: const MaterialApp(home: TechnicianMenuView()),
  );
}

void main() {
  testWidgets('Technician tabs display jobs, history and profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_technicianApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.byType(TechnicianHomeView), findsOneWidget);
    expect(find.text('Technician Dashboard'), findsOneWidget);
    expect(find.text('Ready for the road,\nDaniel?'), findsOneWidget);
    expect(find.text('Kwame Boateng'), findsOneWidget);
    expect(find.text('Start Work'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('technician-assigned-count')),
        matching: find.text('01'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('technician-notification-count')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('technician-menu-tab-1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TechnicianJobsView), findsOneWidget);
    expect(find.text('Work & Assignments'), findsOneWidget);
    final pageTitle = tester.widget<Text>(find.text('Work & Assignments'));
    expect(pageTitle.style?.fontSize, 26);
    expect(pageTitle.style?.fontWeight, FontWeight.w700);
    expect(
      tester
          .getSize(find.byKey(const Key('technician-search-search-my-jobs...')))
          .height,
      52,
    );
    expect(find.byKey(const Key('technician-job-tg-job-1001')), findsNothing);
    expect(find.byKey(const Key('technician-job-tg-job-1002')), findsOneWidget);
    expect(
      tester
          .getSize(find.byKey(const Key('technician-job-tg-job-1002')))
          .height,
      84,
    );
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Requested'), findsNothing);
    await tester.drag(
      find.byKey(const Key('technician-my-jobs-scroll')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('technician-job-tg-job-1003')),
    );
    expect(find.text('On the way'), findsOneWidget);

    await tester.tap(find.byKey(const Key('technician-menu-tab-2')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TechnicianHistoryView), findsOneWidget);
    expect(find.text('Job History'), findsOneWidget);
    expect(find.byKey(const Key('technician-job-tg-job-0998')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('technician-history-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('technician-job-tg-job-0992')),
    );
    expect(find.text('Completed'), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('technician-menu-tab-3')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TechnicianProfileView), findsOneWidget);
    expect(find.text('Test User').first, findsOneWidget);
    expect(find.text('Address Details'), findsNothing);
    expect(find.byKey(const Key('technician-profile-address')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Technician dashboard and jobs advance through statuses', (
    tester,
  ) async {
    await tester.pumpWidget(_technicianApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('technician-dashboard-action')),
    );
    await tester.tap(find.byKey(const Key('technician-dashboard-action')));
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byType(TechnicianMenuView))
          .read<TechnicianHomeProvider>()
          .nextOrder
          ?.status
          .name,
      'onTheWay',
    );
    final homeAction = tester.widget<FilledButton>(
      find.byKey(const Key('technician-dashboard-action')),
    );
    expect(((homeAction.child as Row).children.first as Text).data, 'End Work');

    await tester.tap(find.byKey(const Key('technician-menu-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('On the way'), findsOneWidget);
    await tester.tap(find.byKey(const Key('technician-job-tg-job-1002')));
    await tester.pumpAndSettle();
    expect(find.text('Start Work'), findsOneWidget);
    expect(
      find.text('East Legon, Apt 4B, Accra, Greater Accra, GA-100-0001, Ghana'),
      findsOneWidget,
    );
    expect(find.text('Total: GHS 110.00'), findsOneWidget);
    expect(find.text('+233240001122'), findsOneWidget);
    await tester.tap(find.byKey(const Key('technician-job-advance')));
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byType(TechnicianMenuView))
          .read<TechnicianJobsProvider>()
          .completedCount,
      3,
    );
    expect(find.byKey(const Key('technician-job-tg-job-1002')), findsOneWidget);
    await tester.tap(find.byKey(const Key('technician-job-tg-job-1002')));
    await tester.pumpAndSettle();
    expect(find.text('End Work'), findsOneWidget);
    await tester.tap(find.byKey(const Key('technician-job-advance')));
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byType(TechnicianMenuView))
          .read<TechnicianJobsProvider>()
          .completedCount,
      4,
    );
    expect(find.byKey(const Key('technician-job-tg-job-1002')), findsNothing);

    await tester.drag(
      find.byKey(const Key('technician-my-jobs-scroll')),
      const Offset(0, 700),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('technician-search-search-my-jobs...')),
    );
    await tester.enterText(
      find.byKey(const Key('technician-search-search-my-jobs...')),
      'Akosua',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('technician-job-tg-job-1003')), findsOneWidget);
    expect(find.byKey(const Key('technician-job-tg-job-1001')), findsNothing);
  });

  testWidgets('Technician login opens the Technician dashboard', (
    tester,
  ) async {
    final chooseApp = ChooseAppProvider()
      ..selectApp(ChooseAppProvider.technicianApp);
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
          Provider<TechnicianHomeApi>(
            create: (_) => TechnicianHomeApi(createFakeApiClient()),
          ),
          Provider<TechnicianOrdersApi>(
            create: (_) => TechnicianOrdersApi(createFakeApiClient()),
          ),
          Provider<TechnicianHistoryApi>(
            create: (_) => TechnicianHistoryApi(createFakeApiClient()),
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
      'technician@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'ValidPass123',
    );
    await tester.ensureVisible(find.text('Log in securely'));
    await tester.tap(find.text('Log in securely'));
    await tester.pumpAndSettle();

    expect(find.byType(TechnicianMenuView), findsOneWidget);
    expect(find.text('Technician Dashboard'), findsOneWidget);
    expect(
      tester
          .element(find.byType(TechnicianMenuView))
          .read<AuthSessionProvider>()
          .accessToken,
      'test-access-token',
    );
  });

  testWidgets('Login rejects an account that belongs to a different role', (
    tester,
  ) async {
    final chooseApp = ChooseAppProvider()
      ..selectApp(ChooseAppProvider.customerApp);
    final session = AuthSessionProvider();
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
          ChangeNotifierProvider.value(value: session),
          ChangeNotifierProvider.value(value: chooseApp),
          ChangeNotifierProvider(create: (_) => LoginProvider()),
        ],
        child: const MaterialApp(home: LoginView()),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'technician@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'ValidPass123',
    );
    await tester.ensureVisible(find.text('Log in securely'));
    await tester.tap(find.text('Log in securely'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsOneWidget);
    expect(
      find.textContaining('This account belongs to Technician.'),
      findsOneWidget,
    );
    expect(session.isAuthenticated, isFalse);
  });

  testWidgets('Technician profile loads and saves supported API fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_technicianApp());
    await tester.tap(find.byKey(const Key('technician-menu-tab-3')));
    await tester.pumpAndSettle();

    final emailField = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('technician-profile-email')),
        matching: find.byType(EditableText),
      ),
    );
    final mobileField = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('technician-profile-mobile')),
        matching: find.byType(EditableText),
      ),
    );
    expect(emailField.readOnly, isTrue);
    expect(mobileField.readOnly, isFalse);

    await tester.ensureVisible(
      find.byKey(const Key('technician-profile-name')),
    );
    await tester.enterText(
      find.byKey(const Key('technician-profile-name')),
      'Updated Technician',
    );
    await tester.ensureVisible(
      find.byKey(const Key('technician-profile-mobile')),
    );
    await tester.enterText(
      find.byKey(const Key('technician-profile-mobile')),
      '+233201111111',
    );
    await tester.pump();

    final profile = tester
        .element(find.byType(TechnicianMenuView))
        .read<TechnicianProfileProvider>();
    expect(profile.name, 'Updated Technician');
    expect(profile.mobileNumber, '+233201111111');

    await tester.ensureVisible(
      find.byKey(const Key('technician-profile-save')),
    );
    await tester.tap(find.byKey(const Key('technician-profile-save')));
    await tester.pumpAndSettle();
    expect(profile.name, 'Updated Technician');
  });

  testWidgets('Technician profile validates the visible required fields', (
    tester,
  ) async {
    await tester.pumpWidget(_technicianApp());
    await tester.tap(find.byKey(const Key('technician-menu-tab-3')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('technician-profile-name')),
      '',
    );
    await tester.enterText(
      find.byKey(const Key('technician-profile-mobile')),
      '',
    );
    await tester.ensureVisible(
      find.byKey(const Key('technician-profile-save')),
    );
    await tester.tap(find.byKey(const Key('technician-profile-save')));
    await tester.pumpAndSettle();

    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Mobile number is required'), findsOneWidget);
    expect(find.text('Address Details'), findsNothing);
  });

  testWidgets('Technician notifications filter and mark updates read', (
    tester,
  ) async {
    await tester.pumpWidget(_technicianApp());
    await tester.tap(find.byKey(const Key('technician-notifications')));
    await tester.pumpAndSettle();

    expect(find.byType(TechnicianNotificationsView), findsOneWidget);
    expect(find.text('New job assigned'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('technician-notification-filter-unread')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('technician-notification-item-new-job')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('technician-notification-item-job-completed')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('technician-notifications-mark-all-read')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No notifications'), findsOneWidget);
    expect(
      find.text('You’re all caught up on technician updates.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('technician-notifications-back')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('technician-notification-count')),
      findsNothing,
    );
  });

  testWidgets('Technician profile opens the notification page', (tester) async {
    await tester.pumpWidget(_technicianApp());
    await tester.tap(find.byKey(const Key('technician-menu-tab-3')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('technician-profile-option-notifications')),
    );
    await tester.tap(
      find.byKey(const Key('technician-profile-option-notifications')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TechnicianNotificationsView), findsOneWidget);
    expect(find.text('New job assigned'), findsOneWidget);
  });
}
