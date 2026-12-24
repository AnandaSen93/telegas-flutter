import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/initial_pages/login/login_api.dart';
import 'package:telegas/views/initial_pages/register/register_api.dart';
import 'package:telegas/views/initial_pages/otp_verification/otp_verification_api.dart';
import 'package:provider/provider.dart';
import 'package:telegas/main.dart';
import 'package:telegas/views/shared/auth/auth_session_provider.dart';
import 'package:telegas/views/initial_pages/login/login_response.dart';
import 'package:telegas/views/customer/home/customer_home_provider.dart';
import 'package:telegas/views/customer/home/customer_home_api.dart';
import 'package:telegas/views/customer/home/customer_home_view.dart';
import 'package:telegas/views/customer/orders/customer_orders_api.dart';
import 'package:telegas/views/customer/menu/menu_provider.dart';
import 'package:telegas/views/customer/menu/menu_view.dart';
import 'package:telegas/views/customer/notifications/notification_list_view.dart';
import 'package:telegas/views/customer/notifications/notification_provider.dart';
import 'package:telegas/views/customer/orders/order_list_view.dart';
import 'package:telegas/views/customer/orders/customer_orders_provider.dart';
import 'package:telegas/views/customer/others/others_provider.dart';
import 'package:telegas/views/customer/others/others_view.dart';
import 'package:telegas/views/customer/profile/customer_profile_provider.dart';
import 'package:telegas/views/customer/profile/customer_profile_view.dart';
import 'package:telegas/views/customer/services/customer_services_api.dart';
import 'package:telegas/views/customer/services/customer_services_provider.dart';
import 'package:telegas/views/customer/services/customer_services_view.dart';
import 'package:telegas/views/customer/services/order_confirmed_view.dart';
import 'package:telegas/views/initial_pages/choose_app/choose_app_provider.dart';
import 'package:telegas/views/initial_pages/choose_app/choose_app_view.dart';
import 'package:telegas/views/initial_pages/login/login_provider.dart';
import 'package:telegas/views/initial_pages/login/login_view.dart';
import 'package:telegas/views/initial_pages/onboarding/onboarding_view.dart';
import 'package:telegas/views/initial_pages/otp_verification/email_verified_view.dart';
import 'package:telegas/views/initial_pages/otp_verification/otp_verification_view.dart';
import 'package:telegas/views/initial_pages/register/register_view.dart';
import 'package:telegas/views/initial_pages/splash/splash_view.dart';
import 'package:telegas/views/shared/profile/profile_api.dart';
import 'package:telegas/views/partner/estate/menu/estate_partner_menu_provider.dart';
import 'package:telegas/views/partner/estate/menu/estate_partner_menu_view.dart';
import 'package:telegas/views/partner/estate/profile/estate_partner_profile_view.dart';
import 'package:telegas/views/partner/estate/earnings/estate_partner_earnings_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_add_unit_view.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_units_view.dart';
import 'package:telegas/views/partner/referral_affiliate/customers/referral_affiliate_customers_view.dart';
import 'package:telegas/views/partner/referral_affiliate/earnings/referral_affiliate_earnings_view.dart';
import 'package:telegas/views/partner/referral_affiliate/menu/referral_affiliate_menu_provider.dart';
import 'package:telegas/views/partner/referral_affiliate/menu/referral_affiliate_menu_view.dart';
import 'package:telegas/views/partner/referral_affiliate/profile/referral_affiliate_profile_view.dart';
import 'package:telegas/shared/theme/app_design.dart';
import 'support/fake_api_client.dart';

void main() {
  testWidgets(
    'shows onboarding after the splash and advances through all slides',
    (tester) async {
      await tester.pumpWidget(MyApp(apiClient: createFakeApiClient()));

      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, 'assets/images/splash.png');
      expect(image.fit, BoxFit.cover);
      expect(find.byType(SplashView), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1999));
      expect(find.byType(SplashView), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingView), findsOneWidget);
      expect(find.text('Smart Water Supply'), findsOneWidget);
      expect(
        (tester.widget<Image>(find.byType(Image)).image as AssetImage)
            .assetName,
        'assets/images/water_supply.png',
      );

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Smart Gas Management'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('All Your Utilities, One App'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.byType(ChooseAppView), findsOneWidget);
      expect(find.text('Choose Your App'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Partner / Affiliate'), findsOneWidget);
      expect(find.text('Estate Manager'), findsOneWidget);
      expect(find.text('Referrals, earnings and estates'), findsNWidgets(2));
      expect(find.text('Distributor'), findsOneWidget);
      expect(find.text('Technician'), findsOneWidget);

      await tester.tap(find.text('Partner / Affiliate'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);
      expect(find.text('Partner / Affiliate'), findsOneWidget);

      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterView), findsOneWidget);
      expect(find.text('Partner / Affiliate'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('register-submit')));
      await tester.tap(find.byKey(const Key('register-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Mobile number is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
      expect(find.text('Please accept the terms to continue'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('register-name')));
      await tester.enterText(
        find.byKey(const Key('register-name')),
        'Test Person',
      );
      await tester.enterText(
        find.byKey(const Key('register-email')),
        'person@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register-mobile')),
        '+15551234567',
      );
      await tester.enterText(
        find.byKey(const Key('register-password')),
        'ValidPass123',
      );
      await tester.enterText(
        find.byKey(const Key('register-confirm-password')),
        'ValidPass123',
      );
      await tester.ensureVisible(
        find.byKey(const Key('register-partner-type')),
      );
      await tester.tap(find.byKey(const Key('register-partner-type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AGENT'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('register-terms')));
      await tester.tap(find.byKey(const Key('register-terms')));
      await tester.ensureVisible(find.byKey(const Key('register-submit')));
      await tester.tap(find.byKey(const Key('register-submit')));
      await tester.pumpAndSettle();
      expect(find.byType(OtpVerificationView), findsOneWidget);
      expect(find.textContaining('person@example.com'), findsOneWidget);

      await tester.ensureVisible(find.text('Verify email'));
      await tester.tap(find.text('Verify email'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the verification code'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('otp-code')));
      await tester.enterText(find.byKey(const Key('otp-code')), '654321');
      await tester.ensureVisible(find.text('Verify email'));
      await tester.tap(find.text('Verify email'));
      await tester.pumpAndSettle();
      expect(
        find.text('That code is incorrect. Check it and try again.'),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(const Key('otp-code')), '123456');
      await tester.ensureVisible(find.text('Verify email'));
      await tester.tap(find.text('Verify email'));
      await tester.pumpAndSettle();
      expect(find.byType(EmailVerifiedView), findsOneWidget);
      expect(find.text('Email verified'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue to login'));
      await tester.tap(find.text('Continue to login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);

      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterView), findsOneWidget);
      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);

      await tester.tap(find.byKey(const Key('login-forgot-password')));
      await tester.pumpAndSettle();
      expect(find.text('Reset your password'), findsOneWidget);
      expect(
        find.textContaining('linked to your TeleGas account'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('login-forgot-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('login-forgot-email')),
        'not-an-email',
      );
      await tester.tap(find.byKey(const Key('login-forgot-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('login-forgot-email')),
        'person@example.com',
      );
      await tester.tap(find.byKey(const Key('login-forgot-submit')));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);
      expect(find.text('Password reset request submitted.'), findsOneWidget);

      await tester.ensureVisible(find.text('Log in securely'));
      await tester.tap(find.text('Log in securely'));
      await tester.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('login-email')));
      await tester.enterText(find.byKey(const Key('login-email')), 'invalid');
      await tester.enterText(find.byKey(const Key('login-password')), 'short');
      await tester.ensureVisible(find.text('Log in securely'));
      await tester.tap(find.text('Log in securely'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 8 characters'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('login-email')),
        'person@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login-password')),
        'ValidPass123',
      );
      await tester.ensureVisible(find.text('Log in securely'));
      await tester.tap(find.text('Log in securely'));
      await tester.pumpAndSettle();
      expect(find.byType(ReferralAffiliateMenuView), findsOneWidget);
      expect(find.text('Referral Affiliate'), findsOneWidget);
      expect(find.text('Good Morning, Jenny'), findsOneWidget);
      expect(find.byKey(const Key('affiliate-balance-card')), findsOneWidget);
      expect(find.text('GH¢ 12,480.00'), findsOneWidget);
      expect(find.byKey(const Key('affiliate-referral-stats')), findsOneWidget);
      expect(find.text('Your referral code'), findsOneWidget);
      expect(find.text('TG-MERIDIAN-104'), findsOneWidget);
      expect(find.text('Recent referrals'), findsOneWidget);
      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('Earnings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(
        tester
            .element(find.byType(ReferralAffiliateMenuView))
            .read<ReferralAffiliateMenuProvider>()
            .selectedIndex,
        0,
      );

      await tester.tap(find.byKey(const Key('referral-affiliate-menu-tab-1')));
      await tester.pumpAndSettle();
      expect(find.byType(ReferralAffiliateCustomersView), findsOneWidget);
      expect(find.text('Manage your customers from anywhere.'), findsOneWidget);
      expect(find.text('Akosua Frimpong'), findsNWidgets(2));
      expect(find.text('Yaw Owusu'), findsOneWidget);
      expect(find.text('Verification pending'), findsOneWidget);
      expect(find.text('Add Customer'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('affiliate-customer-search')),
        'Yaw',
      );
      await tester.pumpAndSettle();
      expect(find.text('Yaw Owusu'), findsOneWidget);
      expect(find.text('Nana Osei'), findsNothing);

      await tester.tap(find.byKey(const Key('referral-affiliate-menu-tab-2')));
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(ReferralAffiliateMenuView))
            .read<ReferralAffiliateMenuProvider>()
            .selectedIndex,
        2,
      );
      expect(find.byType(ReferralAffiliateEarningsView), findsOneWidget);
      expect(
        find.text('Review your commissions and offline settlement history.'),
        findsOneWidget,
      );
      expect(find.text('Total commission'), findsOneWidget);
      expect(find.text('GH¢ 3,240.00'), findsOneWidget);
      expect(
        find.byKey(const Key('affiliate-earnings-search')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('affiliate-earning-TG-COM-1048-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('affiliate-earning-TG-COM-1048-1')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('affiliate-earnings-search')),
        'Paid',
      );
      await tester.pumpAndSettle();
      expect(find.text('Referral commission settlement'), findsOneWidget);
      expect(find.text('Pending bank settlement'), findsNothing);

      await tester.tap(find.byKey(const Key('referral-affiliate-menu-tab-3')));
      await tester.pumpAndSettle();
      expect(find.byType(ReferralAffiliateProfileView), findsOneWidget);
      expect(find.text('Test User').first, findsOneWidget);
      expect(find.text('Referral Affiliate'), findsOneWidget);
      expect(find.text('TG-MERIDIAN-104'), findsOneWidget);
      expect(find.byKey(const Key('affiliate-profile-email')), findsOneWidget);
      expect(find.byKey(const Key('affiliate-profile-mobile')), findsOneWidget);
      expect(
        find.byKey(const Key('affiliate-profile-date-of-birth')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('affiliate-profile-city')), findsOneWidget);
      expect(find.byKey(const Key('affiliate-profile-region')), findsOneWidget);
      expect(
        find.byKey(const Key('affiliate-profile-address')),
        findsOneWidget,
      );
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Support'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms and Condition'), findsOneWidget);
      expect(find.text('Account & Support'), findsNothing);
      await tester.ensureVisible(
        find.byKey(const Key('affiliate-profile-save')),
      );
      await tester.tap(find.byKey(const Key('affiliate-profile-save')));
      await tester.pumpAndSettle();
      expect(find.text('Email address is required'), findsNothing);
      await tester.ensureVisible(
        find.byKey(const Key('affiliate-profile-option-settings')),
      );
      await tester.tap(
        find.byKey(const Key('affiliate-profile-option-settings')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Manage your sign-in security or review account options.'),
        findsOneWidget,
      );
      expect(find.text('Change password'), findsOneWidget);
      expect(find.text('Delete account'), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ReferralAffiliateProfileView)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ReferralAffiliateProfileView), findsOneWidget);

      Navigator.of(
        tester.element(find.byType(ReferralAffiliateMenuView)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ChooseAppView), findsOneWidget);
      await tester.ensureVisible(find.text('Estate Manager'));
      await tester.tap(find.text('Estate Manager'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('login-email')),
        'estate@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login-password')),
        'ValidPass123',
      );
      await tester.ensureVisible(find.text('Log in securely'));
      await tester.tap(find.text('Log in securely'));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerMenuView), findsOneWidget);
      expect(find.text('Estate Partner'), findsOneWidget);
      expect(find.text('Cantonments Gardens'), findsOneWidget);
      expect(find.text('TG-EST-001 · Greater Accra'), findsOneWidget);
      expect(find.text('Estates'), findsWidgets);
      expect(find.text('Gas Connected'), findsOneWidget);
      expect(find.text('Active Customers'), findsOneWidget);
      expect(find.text('Earnings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(
        tester
            .element(find.byType(EstatePartnerMenuView))
            .read<EstatePartnerMenuProvider>()
            .selectedIndex,
        0,
      );
      await tester.ensureVisible(find.byKey(const Key('estate-add-unit')));
      await tester.tap(find.byKey(const Key('estate-add-unit')));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerAddUnitView), findsOneWidget);
      await tester.tap(find.byKey(const Key('estate-add-unit-back')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('estate-partner-menu-tab-1')));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerUnitsView), findsOneWidget);
      expect(
        find.text('Manage occupancy and gas connection mapping.'),
        findsOneWidget,
      );
      expect(find.text('Estate B14'), findsOneWidget);
      expect(find.text('Estate C08'), findsOneWidget);
      expect(find.text('Estate D22'), findsOneWidget);
      expect(find.text('Occupied'), findsNWidgets(2));
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Vacant'), findsNWidgets(2));
      await tester.enterText(
        find.byKey(const Key('estate-unit-search')),
        'B14',
      );
      await tester.pumpAndSettle();
      expect(find.text('Estate B14'), findsOneWidget);
      expect(find.text('Estate C08'), findsNothing);
      await tester.enterText(find.byKey(const Key('estate-unit-search')), '');
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('estate-upload-housing-units')),
      );
      await tester.tap(find.byKey(const Key('estate-upload-housing-units')));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerAddUnitView), findsOneWidget);
      await tester.tap(find.byKey(const Key('estate-add-unit-back')));
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(EstatePartnerMenuView))
            .read<EstatePartnerMenuProvider>()
            .selectedIndex,
        1,
      );
      await tester.tap(find.byKey(const Key('estate-partner-menu-tab-2')));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerEarningsView), findsOneWidget);
      expect(
        find.text('Review your commissions and offline settlement history.'),
        findsOneWidget,
      );
      expect(find.text('Total commission'), findsOneWidget);
      expect(find.text('Pending settlement'), findsOneWidget);
      expect(find.text('Cantonments Gardens'), findsNWidgets(2));
      expect(find.text('Estate Commission Settlement'), findsOneWidget);
      expect(find.text('Pending Bank Settlement'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('estate-earnings-search')),
        'TG-SET-0881',
      );
      await tester.pumpAndSettle();
      expect(find.text('Estate Commission Settlement'), findsOneWidget);
      expect(find.text('Pending Bank Settlement'), findsNothing);
      await tester.enterText(
        find.byKey(const Key('estate-earnings-search')),
        '',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('estate-partner-menu-tab-3')));
      await tester.pumpAndSettle();
      expect(find.byType(EstatePartnerProfileView), findsOneWidget);
      expect(find.text('Cantonments Gardens'), findsOneWidget);
      expect(find.text('Estate Partner'), findsOneWidget);
      expect(find.byKey(const Key('estate-profile-email')), findsOneWidget);
      expect(find.byKey(const Key('estate-profile-mobile')), findsOneWidget);
      expect(find.byKey(const Key('estate-profile-gender')), findsOneWidget);
      expect(
        find.byKey(const Key('estate-profile-date-of-birth')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('estate-profile-city')), findsOneWidget);
      expect(find.byKey(const Key('estate-profile-region')), findsOneWidget);
      expect(find.byKey(const Key('estate-profile-address')), findsOneWidget);
      expect(
        find.byKey(const Key('estate-profile-option-settings')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const Key('estate-profile-option-settings')),
      );
      await tester.tap(find.byKey(const Key('estate-profile-option-settings')));
      await tester.pumpAndSettle();
      expect(find.text('Change password'), findsOneWidget);
      expect(find.text('Delete account'), findsOneWidget);
      Navigator.of(tester.element(find.byType(EstatePartnerProfileView))).pop();
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(EstatePartnerMenuView))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ChooseAppView), findsOneWidget);

      await tester.ensureVisible(find.text('Customer'));
      await tester.tap(find.text('Customer'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('login-email')),
        'customer@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login-password')),
        'ValidPass123',
      );
      await tester.ensureVisible(find.text('Log in securely'));
      await tester.tap(find.text('Log in securely'));
      await tester.pumpAndSettle();
      expect(find.byType(MenuView), findsOneWidget);
      expect(
        tester
            .element(find.byType(MenuView))
            .read<MenuProvider>()
            .selectedIndex,
        0,
      );

      await tester.tap(find.byKey(const Key('menu-tab-1')));
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(MenuView))
            .read<MenuProvider>()
            .selectedIndex,
        1,
      );

      Navigator.of(tester.element(find.byType(MenuView))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ChooseAppView), findsOneWidget);
      await tester.tap(find.text('View Introduction Again'));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingView), findsOneWidget);
      expect(find.text('Smart Water Supply'), findsOneWidget);
    },
  );

  testWidgets(
    'customer home shows only not-purchased packages without purchases',
    (tester) async {
      final session = AuthSessionProvider();
      await session.save(
        const LoginData(
          accessToken: 'test-access-token',
          tokenType: 'bearer',
          user: LoginUser(
            id: 1,
            name: 'Test User',
            email: 'test@example.com',
            phone: '+233200000000',
            userType: 'CUSTOMER',
            status: 'ACTIVE',
          ),
          affiliateProfile: null,
        ),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<CustomerHomeApi>(
              create: (_) => CustomerHomeApi(createFakeApiClient()),
            ),
            ChangeNotifierProvider<AuthSessionProvider>.value(value: session),
            ChangeNotifierProvider(create: (_) => MenuProvider()),
            ChangeNotifierProvider(create: (_) => CustomerHomeProvider()),
            ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ],
          child: const MaterialApp(home: MenuView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Choose Your First Package'), findsOneWidget);
      expect(
        find.text('Stay informed about your water supply and tank levels.'),
        findsOneWidget,
      );
      expect(find.text('Gas monitoring.'), findsNothing);
      expect(find.text('ACTIVE PACKAGE'), findsNothing);
      expect(find.byKey(const Key('home-check-other-products')), findsNothing);
    },
  );

  testWidgets('customer home displays the latest order from the API', (
    tester,
  ) async {
    final session = AuthSessionProvider();
    await session.save(
      const LoginData(
        accessToken: 'test-access-token',
        tokenType: 'bearer',
        user: LoginUser(
          id: 1,
          name: 'Test User',
          email: 'test@example.com',
          phone: '+233200000000',
          userType: 'CUSTOMER',
          status: 'ACTIVE',
        ),
        affiliateProfile: null,
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CustomerHomeApi>(
            create: (_) => CustomerHomeApi(
              createFakeApiClient(customerHomepageHasLatestOrder: true),
            ),
          ),
          ChangeNotifierProvider<AuthSessionProvider>.value(value: session),
          ChangeNotifierProvider(create: (_) => MenuProvider()),
          ChangeNotifierProvider(create: (_) => CustomerHomeProvider()),
        ],
        child: const MaterialApp(home: Scaffold(body: CustomerHomeView())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Orders'), findsOneWidget);
    expect(find.byKey(const Key('home-latest-order-card')), findsOneWidget);
    expect(find.textContaining('TG-ORD-00095'), findsOneWidget);
    expect(find.text('GH¢ 349'), findsWidgets);
  });

  testWidgets('Refill Now opens the Services footer tab', (tester) async {
    final session = AuthSessionProvider();
    await session.save(
      const LoginData(
        accessToken: 'test-access-token',
        tokenType: 'bearer',
        user: LoginUser(
          id: 1,
          name: 'Test User',
          email: 'test@example.com',
          phone: '+233200000000',
          userType: 'CUSTOMER',
          status: 'ACTIVE',
        ),
        affiliateProfile: null,
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CustomerHomeApi>(
            create: (_) => CustomerHomeApi(
              createFakeApiClient(customerHomepageHasPurchase: true),
            ),
          ),
          Provider<CustomerServicesApi>(
            create: (_) => CustomerServicesApi(
              createFakeApiClient(customerHomepageHasPurchase: true),
            ),
          ),
          ChangeNotifierProvider<AuthSessionProvider>.value(value: session),
          ChangeNotifierProvider(create: (_) => MenuProvider()),
          ChangeNotifierProvider(create: (_) => CustomerHomeProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => CustomerServicesProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProfileProvider()),
        ],
        child: const MaterialApp(home: MenuView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-latest-order-card')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('home-refill-now')));
    await tester.tap(find.byKey(const Key('home-refill-now')));
    await tester.pumpAndSettle();

    expect(
      tester.element(find.byType(MenuView)).read<MenuProvider>().selectedIndex,
      1,
    );
    expect(find.byType(CustomerServicesView), findsOneWidget);
    expect(find.text('Customer Service'), findsOneWidget);
  });

  testWidgets('menu opens on Home and selects the requested bottom tab', (
    tester,
  ) async {
    final submittedRefillOrder = <String, dynamic>{};
    final submittedDeliveryAddress = <String, dynamic>{};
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
          Provider<CustomerHomeApi>(
            create: (_) => CustomerHomeApi(
              createFakeApiClient(
                customerHomepageHasPurchase: true,
                customerHomepageHasLatestOrder: true,
                customerHomepageHasWaterPurchase: true,
              ),
            ),
          ),
          Provider<CustomerOrdersApi>(
            create: (_) => CustomerOrdersApi(createFakeApiClient()),
          ),
          Provider<CustomerServicesApi>(
            create: (_) => CustomerServicesApi(
              createFakeApiClient(
                customerHomepageHasPurchase: true,
                customerHomepageHasWaterPurchase: true,
                onRefillOrderRequest: submittedRefillOrder.addAll,
                onDeliveryAddressRequest: submittedDeliveryAddress.addAll,
              ),
            ),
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
                    email: 'test@example.com',
                    phone: '+233200000000',
                    userType: 'CUSTOMER',
                    status: 'ACTIVE',
                  ),
                  affiliateProfile: null,
                ),
              ),
          ),
          ChangeNotifierProvider(create: (_) => MenuProvider()),
          ChangeNotifierProvider(create: (_) => ChooseAppProvider()),
          ChangeNotifierProvider(create: (_) => LoginProvider()),
          ChangeNotifierProvider(create: (_) => CustomerHomeProvider()),
          ChangeNotifierProvider(create: (_) => CustomerServicesProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProfileProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          Provider(create: (_) => const CustomerOrdersProvider()),
          Provider(create: (_) => const OthersProvider()),
        ],
        child: MaterialApp(
          home: const MenuView(),
          routes: {'/login': (_) => const LoginView()},
        ),
      ),
    );

    await tester.pumpAndSettle();
    final provider = tester.element(find.byType(MenuView)).read<MenuProvider>();
    expect(provider.selectedIndex, 0);
    expect(find.text('Good Morning, Test User'), findsOneWidget);
    expect(find.text('ACTIVE PACKAGE'), findsOneWidget);
    final activePackageDropdown = find.byKey(
      const Key('active-package-dropdown'),
    );
    expect(activePackageDropdown, findsOneWidget);
    expect(find.byKey(const Key('device-name-dropdown')), findsNothing);
    expect(
      find.text('Stay informed about your water supply and tank levels.'),
      findsNothing,
    );
    expect(find.byKey(const Key('home-check-other-products')), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Others'), findsOneWidget);

    await tester.tap(activePackageDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gas + Water').last);
    await tester.pumpAndSettle();
    expect(find.text('Combined-Utility'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    await tester.tap(activePackageDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gas').last);
    await tester.pumpAndSettle();
    expect(find.text('Kojo-LPG1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-check-other-products')));
    await tester.pumpAndSettle();

    expect(find.text('Explore Other Products'), findsOneWidget);
    expect(
      find.text('Stay informed about your water supply and tank levels.'),
      findsOneWidget,
    );
    expect(find.text('Gas monitoring.'), findsNothing);
    final homeBackCard = find.byKey(const Key('home-other-products-back'));
    expect(find.text('Back to your product dashboard'), findsOneWidget);
    expect(
      find.descendant(
        of: homeBackCard,
        matching: find.byIcon(Icons.chevron_right),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('home-other-products-back')));
    await tester.pumpAndSettle();

    expect(find.text('ACTIVE PACKAGE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu-tab-1')));
    await tester.pumpAndSettle();
    expect(provider.selectedIndex, 1);
    expect(find.byType(CustomerServicesView), findsOneWidget);

    expect(find.text('Customer Service'), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu-tab-3')));
    await tester.pumpAndSettle();
    expect(provider.selectedIndex, 3);
    expect(find.text('Good Morning, Jenny'), findsNothing);
    expect(find.byType(OthersView), findsOneWidget);
    final othersTitle = tester.widget<Text>(
      find.descendant(
        of: find.byType(OthersView),
        matching: find.text('Others'),
      ),
    );
    expect(othersTitle.style?.fontFamily, AppTypography.headingFontFamily);
    expect(othersTitle.style?.fontSize, 28);
    expect(othersTitle.style?.fontWeight, FontWeight.w700);
    expect(
      find.text('Everything you need to manage your TeleGas experience'),
      findsOneWidget,
    );
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms and Condition'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('others-settings')));
    await tester.tap(find.byKey(const Key('others-settings')));
    await tester.pumpAndSettle();
    final settingsSheet = find.byKey(const Key('settings-options-sheet'));
    final initialSettingsSheetTop = tester.getTopLeft(settingsSheet).dy;
    await tester.drag(settingsSheet, const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(settingsSheet).dy,
      lessThan(initialSettingsSheetTop),
    );
    expect(
      find.text('Manage your sign-in security or review account options.'),
      findsOneWidget,
    );
    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-change-password')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter your current password'), findsOneWidget);
    expect(find.byKey(const Key('settings-old-password')), findsOneWidget);
    expect(find.byKey(const Key('settings-new-password')), findsOneWidget);
    expect(find.byKey(const Key('settings-confirm-password')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('settings-change-password-submit')),
    );
    await tester.tap(find.byKey(const Key('settings-change-password-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your old password'), findsOneWidget);
    expect(find.text('Enter a new password'), findsOneWidget);
    expect(find.text('Confirm your new password'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('settings-old-password')));
    await tester.enterText(
      find.byKey(const Key('settings-old-password')),
      'OldPass123',
    );
    await tester.ensureVisible(find.byKey(const Key('settings-new-password')));
    await tester.enterText(
      find.byKey(const Key('settings-new-password')),
      'NewPass123',
    );
    await tester.ensureVisible(
      find.byKey(const Key('settings-confirm-password')),
    );
    await tester.enterText(
      find.byKey(const Key('settings-confirm-password')),
      'DifferentPass123',
    );
    await tester.ensureVisible(
      find.byKey(const Key('settings-change-password-submit')),
    );
    await tester.tap(find.byKey(const Key('settings-change-password-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('settings-confirm-password')),
    );
    await tester.enterText(
      find.byKey(const Key('settings-confirm-password')),
      'NewPass123',
    );
    await tester.ensureVisible(
      find.byKey(const Key('settings-change-password-submit')),
    );
    await tester.tap(find.byKey(const Key('settings-change-password-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Password changed successfully.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('others-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    expect(find.text('Delete account?'), findsOneWidget);
    expect(
      find.textContaining('your account and data will not be deleted'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('settings-delete-account-no')));
    await tester.pumpAndSettle();
    expect(find.byType(OthersView), findsOneWidget);
    expect(find.text('Delete account?'), findsNothing);

    await tester.tap(find.byKey(const Key('others-notifications')));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationListView), findsOneWidget);
    await tester.tap(find.byKey(const Key('notification-filter-unread')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notification-item-low-gas')), findsOneWidget);
    expect(
      tester
          .element(find.byType(NotificationListView))
          .read<NotificationProvider>()
          .unreadCount,
      3,
    );
    await tester.tap(find.byKey(const Key('notification-item-low-gas')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notification-item-low-gas')), findsNothing);
    expect(
      tester
          .element(find.byType(NotificationListView))
          .read<NotificationProvider>()
          .unreadCount,
      2,
    );
    await tester.tap(find.byKey(const Key('notifications-back')));
    await tester.pumpAndSettle();
    expect(find.byType(OthersView), findsOneWidget);

    expect(find.byTooltip('Notifications'), findsNothing);

    await tester.tap(find.byKey(const Key('menu-tab-0')));
    await tester.pumpAndSettle();
    expect(find.text('Kojo-LPG1'), findsOneWidget);
    expect(find.text('MAC ID: c3:cb:53:17:99:5d'), findsOneWidget);
    expect(find.text('10.7%'), findsOneWidget);
    expect(find.text('Time to plan your refill'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byKey(const Key('home-quick-action-water')),
        matching: find.text('Gas'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('home-quick-action-request-service')),
        matching: find.text('Request Service'),
      ),
      findsOneWidget,
    );

    for (final quickAction in const [
      Key('home-quick-action-water'),
      Key('home-quick-action-request-service'),
    ]) {
      await tester.ensureVisible(find.byKey(quickAction));
      await tester.tap(find.byKey(quickAction));
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(MenuView))
            .read<MenuProvider>()
            .selectedIndex,
        1,
      );
      expect(find.byType(CustomerServicesView), findsOneWidget);
      await tester.tap(find.byKey(const Key('menu-tab-0')));
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.byKey(const Key('home-view-all-orders')));
    await tester.tap(find.byKey(const Key('home-view-all-orders')));
    await tester.pumpAndSettle();
    expect(find.byType(OrderListView), findsOneWidget);
    expect(find.textContaining('Order List'), findsOneWidget);
    expect(find.byKey(const Key('order-card-TG-ORD-1001')), findsOneWidget);
    expect(find.text('Requested'), findsWidgets);
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('On the way'), findsWidgets);
    expect(find.text('Completed'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const Key('order-card-TG-ORD-0996')),
      300,
      scrollable: find.descendant(
        of: find.byKey(const Key('customer-order-list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.byKey(const Key('order-card-TG-ORD-0996')), findsOneWidget);
    await tester.tap(find.byKey(const Key('orders-back')));
    await tester.pumpAndSettle();
    expect(find.byType(MenuView), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Customer Service'), findsOneWidget);
    expect(find.text('Request water delivery'), findsOneWidget);
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final dayAfterTomorrow = DateTime(today.year, today.month, today.day + 2);
    expect(
      tester
          .element(find.byType(CustomerServicesView))
          .read<CustomerServicesProvider>()
          .selectedDeliveryDate!
          .day,
      tomorrow.day,
    );
    expect(find.text('10:00 AM - 06:00 PM'), findsOneWidget);
    expect(find.text('Unavailable slot'), findsNothing);
    for (final subscriptionId in const [94, 45, 46]) {
      final utilityCard = find.byKey(Key('service-utility-$subscriptionId'));
      expect(utilityCard, findsOneWidget);
      expect(
        find.descendant(of: utilityCard, matching: find.byType(Icon)),
        findsOneWidget,
      );
      final utilitySize = tester.getSize(utilityCard);
      expect(utilitySize.height, greaterThanOrEqualTo(72));
    }
    expect(find.text('10 L - GH¢ 10'), findsOneWidget);
    expect(find.text('GH¢ 18'), findsOneWidget);
    await tester.tap(find.byKey(const Key('service-utility-45')));
    await tester.pumpAndSettle();
    expect(find.text('Refill your gas'), findsOneWidget);
    expect(find.text('10 L - GH¢ 55'), findsOneWidget);
    expect(find.text('GH¢ 105'), findsOneWidget);
    await tester.tap(find.byKey(const Key('service-utility-94')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('service-delivery-date-1')),
    );
    await tester.tap(find.byKey(const Key('service-delivery-date-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('service-time-slot-8')), findsOneWidget);
    expect(find.text('09:00 AM - 12:00 PM'), findsOneWidget);
    expect(find.text('10:00 AM - 06:00 PM'), findsNothing);
    expect(
      tester
          .element(find.byType(CustomerServicesView))
          .read<CustomerServicesProvider>()
          .selectedDeliveryDate!
          .day,
      dayAfterTomorrow.day,
    );
    await tester.tap(find.byKey(const Key('service-delivery-date-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('service-time-slot-7')), findsOneWidget);
    expect(find.text('10:00 AM - 06:00 PM'), findsOneWidget);

    expect(find.textContaining('Delivery note'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('service-delivery-note'))).height,
      64,
    );
    expect(
      (tester
                  .widget<Container>(
                    find.byKey(const Key('service-quantity-section')),
                  )
                  .decoration!
              as BoxDecoration)
          .color,
      AppColors.white,
    );
    expect(
      (tester
                  .widget<Container>(
                    find.byKey(const Key('service-delivery-note-section')),
                  )
                  .decoration!
              as BoxDecoration)
          .color,
      AppColors.white,
    );
    await tester.tap(find.byKey(const Key('service-utility-94')));
    await tester.pumpAndSettle();
    expect(find.text('Request water delivery'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('service-variant-dropdown')),
    );
    await tester.tap(find.byKey(const Key('service-variant-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12 L - GH¢ 13').last);
    await tester.pumpAndSettle();
    expect(find.text('GH¢ 21'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('service-change-address')));
    await tester.tap(find.byKey(const Key('service-change-address')));
    await tester.pumpAndSettle();
    expect(find.text('Change delivery address'), findsOneWidget);
    expect(find.byKey(const Key('service-address-city')), findsOneWidget);
    expect(find.byKey(const Key('service-address-region')), findsOneWidget);
    expect(find.byKey(const Key('service-address-address')), findsOneWidget);
    expect(
      find.byKey(const Key('service-address-address-line-2')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('service-address-country')), findsOneWidget);
    expect(
      find.byKey(const Key('service-address-postal-code')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('service-address-landmark')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('service-address-address')),
      '15 Independence Ave',
    );
    await tester.enterText(
      find.byKey(const Key('service-address-address-line-2')),
      'Apt 4B',
    );
    await tester.enterText(
      find.byKey(const Key('service-address-postal-code')),
      'GA-100-0001',
    );
    await tester.enterText(
      find.byKey(const Key('service-address-landmark')),
      'Near Clock Tower',
    );
    await tester.ensureVisible(find.byKey(const Key('service-address-save')));
    await tester.tap(find.byKey(const Key('service-address-save')));
    await tester.pumpAndSettle();
    final serviceContext = tester.element(find.byType(CustomerServicesView));
    final profileProvider = serviceContext.read<CustomerProfileProvider>();
    expect(profileProvider.city, 'Accra');
    expect(profileProvider.region, 'Greater Accra');
    expect(profileProvider.address, '15 Independence Ave');
    expect(profileProvider.addressLine2, 'Apt 4B');
    expect(profileProvider.country, 'Ghana');
    expect(profileProvider.postalCode, 'GA-100-0001');
    expect(profileProvider.landmark, 'Near Clock Tower');
    expect(
      find.text('15 Independence Ave, Apt 4B, Accra, Greater Accra'),
      findsOneWidget,
    );
    expect(submittedDeliveryAddress, {
      'address_line1': '15 Independence Ave',
      'address_line2': 'Apt 4B',
      'city': 'Accra',
      'country': 'Ghana',
      'landmark': 'Near Clock Tower',
      'postal_code': 'GA-100-0001',
      'state_region': 'Greater Accra',
    });

    await tester.ensureVisible(
      find.byKey(const Key('service-quantity-increment')),
    );
    await tester.tap(find.byKey(const Key('service-quantity-increment')));
    await tester.pumpAndSettle();
    expect(find.text('GH¢ 42'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('service-review-order')));
    await tester.tap(find.byKey(const Key('service-review-order')));
    await tester.pumpAndSettle();
    expect(
      find.text('Select a delivery time slot before continuing.'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const Key('service-choose-delivery-date')),
    );
    await tester.tap(find.byKey(const Key('service-choose-delivery-date')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('${tomorrow.day}').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(
      tester
          .element(find.byType(MenuView))
          .read<CustomerServicesProvider>()
          .selectedDeliveryDate!
          .day,
      tomorrow.day,
    );
    final formattedDeliveryDate =
        '${tomorrow.year.toString().padLeft(4, '0')}-'
        '${tomorrow.month.toString().padLeft(2, '0')}-'
        '${tomorrow.day.toString().padLeft(2, '0')}';
    expect(
      tester
          .element(find.byType(MenuView))
          .read<CustomerServicesProvider>()
          .selectedTimeSlot,
      isNull,
    );
    await tester.ensureVisible(find.byKey(const Key('service-review-order')));
    await tester.tap(find.byKey(const Key('service-review-order')));
    await tester.pumpAndSettle();
    expect(
      find.text('Select a delivery time slot before continuing.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('service-time-slot-7')));
    await tester.tap(find.byKey(const Key('service-time-slot-7')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('service-selected-delivery-summary')),
      findsOneWidget,
    );
    expect(
      tester
          .element(find.byType(MenuView))
          .read<CustomerServicesProvider>()
          .selectedTimeSlot,
      7,
    );

    await tester.ensureVisible(find.byKey(const Key('service-delivery-note')));
    await tester.enterText(
      find.byKey(const Key('service-delivery-note')),
      'Call before arrival',
    );
    await tester.ensureVisible(find.byKey(const Key('service-review-order')));
    await tester.tap(find.byKey(const Key('service-review-order')));
    await tester.pumpAndSettle();
    expect(find.byType(OrderConfirmedView), findsOneWidget);
    expect(submittedRefillOrder, {
      'customer_notes': 'Call before arrival',
      'delivery_date': formattedDeliveryDate,
      'delivery_slot_id': 7,
      'payment_method': 'DIRECT',
      'product_id': 59,
      'quantity': 2,
      'variation_id': 70,
    });
    await tester.tap(find.byKey(const Key('order-confirmed-back')));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerServicesView), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu-tab-0')));
    await tester.pumpAndSettle();
    expect(find.text('ACTIVE PACKAGE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu-tab-2')));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerProfileView), findsOneWidget);
    expect(find.text('Customer Profile'), findsOneWidget);
    expect(find.text('Test User').first, findsOneWidget);
    expect(find.text('Personal Details'), findsOneWidget);
    expect(find.text('Address Details'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('profile-save')));
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required'), findsNothing);
    expect(find.text('Mobile number is required'), findsNothing);
    expect(find.text('Select your gender'), findsNothing);
    expect(find.text('Select your date of birth'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('profile-gender')));
    await tester.tap(find.byKey(const Key('profile-gender')));
    await tester.pumpAndSettle();
    expect(find.text('Non-binary'), findsOneWidget);
    await tester.tap(find.text('Non-binary'));
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byType(CustomerProfileView))
          .read<CustomerProfileProvider>()
          .gender,
      'Non-binary',
    );

    await tester.ensureVisible(find.byKey(const Key('profile-photo-edit')));
    await tester.tap(find.byKey(const Key('profile-photo-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    Navigator.of(tester.element(find.byType(CustomerProfileView))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Gallery'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('profile-logout')));
    await tester.tap(find.byKey(const Key('profile-logout')));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    expect(find.textContaining('TeleGas account'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile-logout-no')));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerProfileView), findsOneWidget);
    expect(find.text('Log out?'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('profile-logout')));
    await tester.tap(find.byKey(const Key('profile-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-logout-yes')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(MenuView), findsNothing);
  });

  testWidgets('confirming account deletion navigates to Login', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthSessionProvider()),
          ChangeNotifierProvider(create: (_) => ChooseAppProvider()),
          ChangeNotifierProvider(create: (_) => LoginProvider()),
          Provider(create: (_) => const OthersProvider()),
        ],
        child: MaterialApp(
          home: const OthersView(),
          routes: {'/login': (_) => const LoginView()},
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('others-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-delete-account-yes')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(OthersView), findsNothing);
  });
}
