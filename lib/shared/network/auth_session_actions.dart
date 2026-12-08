import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_session_provider.dart';

Future<void> logoutToLogin(BuildContext context) async {
  try {
    await context.read<AuthSessionProvider>().clear();
  } on AuthSessionStorageException catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error.message)));
    return;
  }

  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
}
