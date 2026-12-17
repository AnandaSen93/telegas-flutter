import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../customer/home/customer_home_provider.dart';
import '../../customer/menu/menu_provider.dart';
import '../../customer/notifications/notification_provider.dart';
import '../../customer/profile/customer_profile_provider.dart';
import '../../customer/services/customer_services_provider.dart';
import '../../shared/auth/auth_session_provider.dart';

Future<void> logoutToLogin(BuildContext context) async {
  AuthSessionStorageException? storageError;
  try {
    await context.read<AuthSessionProvider>().clear();
  } on AuthSessionStorageException catch (error) {
    storageError = error;
  }

  if (!context.mounted) return;
  clearCustomerSessionData(context);
  if (storageError != null) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(storageError.message)));
  }

  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
}

void clearCustomerSessionData(BuildContext context) {
  context.read<CustomerHomeProvider?>()?.clearSessionData();
  context.read<CustomerProfileProvider?>()?.clearSessionData();
  context.read<CustomerServicesProvider?>()?.clearSessionData();
  context.read<NotificationProvider?>()?.clearSessionData();
  context.read<MenuProvider?>()?.clearSessionData();
}
