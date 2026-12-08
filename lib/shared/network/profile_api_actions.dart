import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api_exception.dart';
import 'app_api.dart';
import 'app_profile_provider.dart';
import 'auth_session_provider.dart';

void initializeAppProfile(BuildContext context, AppProfileProvider profile) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    final api = context.read<AppApi>();
    final session = context.read<AuthSessionProvider>();
    profile.hydrateFromSession(session);
    unawaited(_loadProfile(context, profile, api, session));
  });
}

Future<void> saveAppProfile(
  BuildContext context,
  AppProfileProvider profile,
) async {
  try {
    await profile.saveProfile(
      context.read<AppApi>(),
      context.read<AuthSessionProvider>(),
    );
  } on ApiException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on AuthSessionStorageException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on FormatException {
    if (context.mounted) {
      _showMessage(context, 'The server returned an invalid profile response.');
    }
  }
}

Future<void> _loadProfile(
  BuildContext context,
  AppProfileProvider profile,
  AppApi api,
  AuthSessionProvider session,
) async {
  try {
    await profile.loadProfile(api, session);
  } on ApiException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on AuthSessionStorageException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on FormatException {
    if (context.mounted) {
      _showMessage(context, 'The server returned an invalid profile response.');
    }
  }
}

void _showMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
