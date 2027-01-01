import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'views/partner/estate/home/estate_partner_home_api.dart';
import 'views/partner/estate/earnings/estate_partner_earnings_api.dart';
import 'views/partner/referral_affiliate/customers/referral_affiliate_customers_api.dart';
import 'views/partner/referral_affiliate/earnings/referral_affiliate_earnings_api.dart';
import 'views/partner/referral_affiliate/home/referral_affiliate_home_api.dart';
import 'views/shared/api/api_client.dart';
import 'views/shared/auth/auth_session_actions.dart';
import 'views/shared/auth/auth_session_provider.dart';
import 'views/shared/storage/secure_storage.dart';
import 'views/shared/profile/profile_api.dart';
import 'views/initial_pages/login/login_api.dart';
import 'views/initial_pages/register/register_api.dart';
import 'views/initial_pages/otp_verification/otp_verification_api.dart';
import 'shared/theme/app_design.dart';
import 'views/customer/home/customer_home_provider.dart';
import 'views/customer/home/customer_home_api.dart';
import 'views/customer/menu/menu_provider.dart';
import 'views/customer/menu/menu_view.dart';
import 'views/customer/notifications/notification_provider.dart';
import 'views/customer/orders/customer_orders_api.dart';
import 'views/customer/others/others_provider.dart';
import 'views/customer/profile/customer_profile_provider.dart';
import 'views/customer/services/customer_services_api.dart';
import 'views/customer/services/customer_services_provider.dart';
import 'views/distributor/home/distributor_home_api.dart';
import 'views/distributor/orders/distributor_orders_api.dart';
import 'views/distributor/technicians/distributor_technicians_api.dart';
import 'views/technician/home/technician_home_api.dart';
import 'views/technician/history/technician_history_api.dart';
import 'views/technician/jobs/technician_orders_api.dart';
import 'views/partner/estate/units/estate_partner_estates_api.dart';
import 'views/partner/estate/customers/estate_partner_customers_api.dart';
import 'views/initial_pages/choose_app/choose_app_provider.dart';
import 'views/initial_pages/choose_app/choose_app_view.dart';
import 'views/initial_pages/login/login_provider.dart';
import 'views/initial_pages/login/login_view.dart';
import 'views/initial_pages/onboarding/onboarding_provider.dart';
import 'views/initial_pages/onboarding/onboarding_view.dart';
import 'views/initial_pages/register/register_provider.dart';
import 'views/initial_pages/register/register_view.dart';
import 'views/initial_pages/splash/app_flow_provider.dart';
import 'views/initial_pages/splash/splash_view.dart';

final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
final _navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp(authSessionStorage: FlutterSecureStorageService()));
}

void _showApiMessage(String message) {
  final messenger = _scaffoldMessengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.apiClient, this.authSessionStorage});

  final ApiClient? apiClient;
  final SecureStorage? authSessionStorage;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthSessionProvider _authSessionProvider;

  @override
  void initState() {
    super.initState();
    _authSessionProvider = AuthSessionProvider(
      storage: widget.authSessionStorage,
    );
  }

  @override
  void dispose() {
    _authSessionProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(
          create: (_) =>
              widget.apiClient ??
              ApiClient(
                onSuccessMessage: _showApiMessage,
                onForbidden: () async {
                  try {
                    await _authSessionProvider.clear();
                  } on AuthSessionStorageException {
                    // Return to login even if secure storage could not be cleared.
                  }
                  if (!mounted) return;

                  final context = _navigatorKey.currentContext;

                  if (context != null && context.mounted) {
                    clearCustomerSessionData(context);
                  }

                  _navigatorKey.currentState?.pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                },
              ),
          dispose: (_, client) => client.close(),
        ),
        Provider<LoginApi>(
          create: (context) => LoginApi(context.read<ApiClient>()),
        ),
        Provider<RegisterApi>(
          create: (context) => RegisterApi(context.read<ApiClient>()),
        ),
        Provider<OtpVerificationApi>(
          create: (context) => OtpVerificationApi(context.read<ApiClient>()),
        ),
        Provider<CustomerHomeApi>(
          create: (context) => CustomerHomeApi(context.read<ApiClient>()),
        ),
        Provider<DistributorHomeApi>(
          create: (context) => DistributorHomeApi(context.read<ApiClient>()),
        ),
        Provider<TechnicianHomeApi>(
          create: (context) => TechnicianHomeApi(context.read<ApiClient>()),
        ),
        Provider<EstatePartnerHomeApi>(
          create: (context) => EstatePartnerHomeApi(context.read<ApiClient>()),
        ),
        Provider<EstatePartnerEarningsApi>(
          create: (context) =>
              EstatePartnerEarningsApi(context.read<ApiClient>()),
        ),
        Provider<ReferralAffiliateHomeApi>(
          create: (context) =>
              ReferralAffiliateHomeApi(context.read<ApiClient>()),
        ),
        Provider<ReferralAffiliateCustomersApi>(
          create: (context) =>
              ReferralAffiliateCustomersApi(context.read<ApiClient>()),
        ),
        Provider<ReferralAffiliateEarningsApi>(
          create: (context) =>
              ReferralAffiliateEarningsApi(context.read<ApiClient>()),
        ),
        Provider<EstatePartnerEstatesApi>(
          create: (context) =>
              EstatePartnerEstatesApi(context.read<ApiClient>()),
        ),
        Provider<EstatePartnerCustomersApi>(
          create: (context) =>
              EstatePartnerCustomersApi(context.read<ApiClient>()),
        ),
        Provider<TechnicianOrdersApi>(
          create: (context) => TechnicianOrdersApi(context.read<ApiClient>()),
        ),
        Provider<TechnicianHistoryApi>(
          create: (context) => TechnicianHistoryApi(context.read<ApiClient>()),
        ),
        Provider<CustomerOrdersApi>(
          create: (context) => CustomerOrdersApi(context.read<ApiClient>()),
        ),
        Provider<DistributorOrdersApi>(
          create: (context) => DistributorOrdersApi(context.read<ApiClient>()),
        ),
        Provider<DistributorTechniciansApi>(
          create: (context) =>
              DistributorTechniciansApi(context.read<ApiClient>()),
        ),
        Provider<CustomerServicesApi>(
          create: (context) => CustomerServicesApi(context.read<ApiClient>()),
        ),
        Provider<ProfileApi>(
          create: (context) => ProfileApi(context.read<ApiClient>()),
        ),
        ChangeNotifierProvider<AuthSessionProvider>.value(
          value: _authSessionProvider,
        ),
        ChangeNotifierProvider(create: (_) => AppFlowProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()),
        ChangeNotifierProvider(create: (_) => ChooseAppProvider()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => CustomerHomeProvider()),
        ChangeNotifierProvider(create: (_) => CustomerServicesProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        Provider(create: (_) => const OthersProvider()),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _scaffoldMessengerKey,
        title: 'Telegas',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: ThemeData(
          fontFamily: AppTypography.bodyFontFamily,
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.navy,
            behavior: SnackBarBehavior.floating,
            elevation: 8,
            insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(24)),
            ),
            contentTextStyle: TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          textTheme: const TextTheme(
            bodySmall: TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              fontSize: 12,
            ),
            bodyMedium: TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            bodyLarge: TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              fontSize: 16,
            ),
            titleMedium: TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            titleLarge: TextStyle(
              fontFamily: AppTypography.headingFontFamily,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
            labelLarge: TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        home: const SplashView(),
        routes: {
          '/onboarding': (_) => const OnboardingView(),
          '/choose-app': (_) => const ChooseAppView(),
          '/login': (_) => const LoginView(),
          '/menu': (_) => const MenuView(),
          '/register': (_) => ChangeNotifierProvider(
            create: (_) => RegisterProvider(),
            child: const RegisterView(),
          ),
        },
      ),
    );
  }
}
