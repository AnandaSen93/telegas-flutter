import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../initial_pages/login/login_api.dart';
import '../api/api_exception.dart';
import 'auth_session_provider.dart';

Future<String> submitPasswordChange(
  BuildContext context, {
  required String currentPassword,
  required String newPassword,
  required String confirmPassword,
}) async {
  final accessToken = context.read<AuthSessionProvider>().accessToken;
  if (accessToken == null || accessToken.trim().isEmpty) {
    throw const ApiException(
      message: 'Your login session has expired. Please sign in again.',
    );
  }
  final response = await context.read<LoginApi>().changePassword(
    accessToken: accessToken,
    currentPassword: currentPassword,
    newPassword: newPassword,
    confirmPassword: confirmPassword,
  );
  final message = response['message'];
  return message is String && message.trim().isNotEmpty
      ? message
      : 'Password changed successfully.';
}
