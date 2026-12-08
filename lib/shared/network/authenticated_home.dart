import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../views/customer/menu/menu_view.dart';
import '../../views/distributor/menu/distributor_menu_provider.dart';
import '../../views/distributor/menu/distributor_menu_view.dart';
import '../../views/distributor/notifications/distributor_notifications_provider.dart';
import '../../views/distributor/orders/distributor_orders_provider.dart';
import '../../views/distributor/profile/distributor_profile_provider.dart';
import '../../views/partner/partner_landing_view.dart';
import '../../views/technician/jobs/technician_jobs_provider.dart';
import '../../views/technician/menu/technician_menu_provider.dart';
import '../../views/technician/menu/technician_menu_view.dart';
import '../../views/technician/notifications/technician_notifications_provider.dart';
import '../../views/technician/profile/technician_profile_provider.dart';
import 'login_response.dart';

Widget? authenticatedHomeFor(LoginData session) {
  switch (session.user.userType.toUpperCase()) {
    case 'CUSTOMER':
      return const MenuView();
    case 'DISTRIBUTOR':
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DistributorMenuProvider()),
          ChangeNotifierProvider(create: (_) => DistributorOrdersProvider()),
          ChangeNotifierProvider(create: (_) => DistributorProfileProvider()),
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
          ChangeNotifierProvider(create: (_) => TechnicianJobsProvider()),
          ChangeNotifierProvider(create: (_) => TechnicianProfileProvider()),
          ChangeNotifierProvider(
            create: (_) => TechnicianNotificationsProvider(),
          ),
        ],
        child: const TechnicianMenuView(),
      );
    case 'AFFILIATE':
    case 'ESTATE_MANAGER':
      return const PartnerLandingView();
    default:
      return null;
  }
}
