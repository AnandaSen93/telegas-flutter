import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../customer/menu/menu_view.dart';
import '../../distributor/menu/distributor_menu_provider.dart';
import '../../distributor/menu/distributor_menu_view.dart';
import '../../distributor/home/distributor_home_provider.dart';
import '../../distributor/notifications/distributor_notifications_provider.dart';
import '../../distributor/orders/distributor_orders_provider.dart';
import '../../distributor/profile/distributor_profile_provider.dart';
import '../../distributor/technicians/distributor_technicians_provider.dart';
import '../../partner/estate/earnings/estate_partner_earnings_provider.dart';
import '../../partner/estate/home/estate_partner_home_provider.dart';
import '../../partner/estate/menu/estate_partner_menu_provider.dart';
import '../../partner/estate/menu/estate_partner_menu_view.dart';
import '../../partner/estate/notifications/estate_partner_notifications_provider.dart';
import '../../partner/estate/profile/estate_partner_profile_provider.dart';
import '../../partner/estate/units/estate_partner_units_provider.dart';
import '../../partner/referral_affiliate/customers/referral_affiliate_customers_provider.dart';
import '../../partner/referral_affiliate/earnings/referral_affiliate_earnings_provider.dart';
import '../../partner/referral_affiliate/home/referral_affiliate_home_provider.dart';
import '../../partner/referral_affiliate/menu/referral_affiliate_menu_provider.dart';
import '../../partner/referral_affiliate/menu/referral_affiliate_menu_view.dart';
import '../../partner/referral_affiliate/notifications/referral_affiliate_notifications_provider.dart';
import '../../partner/referral_affiliate/profile/referral_affiliate_profile_provider.dart';
import '../../technician/jobs/technician_jobs_provider.dart';
import '../../technician/home/technician_home_provider.dart';
import '../../technician/menu/technician_menu_provider.dart';
import '../../technician/menu/technician_menu_view.dart';
import '../../technician/notifications/technician_notifications_provider.dart';
import '../../technician/profile/technician_profile_provider.dart';
import '../login/login_response.dart';

Widget? authenticatedHomeFor(LoginData session) {
  switch (session.user.userType.toUpperCase()) {
    case 'CUSTOMER':
      return const MenuView();
    case 'DISTRIBUTOR':
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DistributorMenuProvider()),
          ChangeNotifierProvider(create: (_) => DistributorHomeProvider()),
          ChangeNotifierProvider(create: (_) => DistributorOrdersProvider()),
          ChangeNotifierProvider(create: (_) => DistributorProfileProvider()),
          ChangeNotifierProvider(
            create: (_) => DistributorTechniciansProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => DistributorNotificationsProvider(),
          ),
        ],
        child: const DistributorMenuView(),
      );
    case 'TECHNICIAN':
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TechnicianMenuProvider()),
          ChangeNotifierProvider(create: (_) => TechnicianHomeProvider()),
          ChangeNotifierProvider(create: (_) => TechnicianJobsProvider()),
          ChangeNotifierProvider(create: (_) => TechnicianProfileProvider()),
          ChangeNotifierProvider(
            create: (_) => TechnicianNotificationsProvider(),
          ),
        ],
        child: const TechnicianMenuView(),
      );
    case 'AFFILIATE':
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ReferralAffiliateNotificationsProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ReferralAffiliateMenuProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ReferralAffiliateHomeProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ReferralAffiliateCustomersProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ReferralAffiliateEarningsProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ReferralAffiliateProfileProvider(),
          ),
        ],
        child: const ReferralAffiliateMenuView(),
      );
    case 'ESTATE_MANAGER':
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => EstatePartnerMenuProvider()),
          ChangeNotifierProvider(create: (_) => EstatePartnerHomeProvider()),
          ChangeNotifierProvider(create: (_) => EstatePartnerProfileProvider()),
          ChangeNotifierProvider(
            create: (_) => EstatePartnerNotificationsProvider(),
          ),
          ChangeNotifierProvider(create: (_) => EstatePartnerUnitsProvider()),
          ChangeNotifierProvider(
            create: (_) => EstatePartnerEarningsProvider(),
          ),
        ],
        child: const EstatePartnerMenuView(),
      );
    default:
      return null;
  }
}
