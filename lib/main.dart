import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'shared/theme/app_design.dart';
import 'views/customer/home/customer_home_provider.dart';
import 'views/customer/menu/menu_provider.dart';
import 'views/customer/menu/menu_view.dart';
import 'views/customer/notifications/notification_provider.dart';
import 'views/customer/orders/customer_orders_provider.dart';
import 'views/customer/others/others_provider.dart';
import 'views/customer/profile/customer_profile_provider.dart';
import 'views/customer/services/customer_services_provider.dart';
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

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppFlowProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()),
        ChangeNotifierProvider(create: (_) => ChooseAppProvider()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => CustomerHomeProvider()),
        ChangeNotifierProvider(create: (_) => CustomerServicesProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        Provider(create: (_) => const CustomerOrdersProvider()),
        Provider(create: (_) => const OthersProvider()),
      ],
      child: MaterialApp(
        title: 'Telegas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: AppTypography.bodyFontFamily),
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
