import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/shared/network/api_client.dart';

ApiClient createFakeApiClient() {
  return ApiClient(
    client: MockClient((request) async {
      final path = request.url.path;
      final requestBody = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;

      if (path == '/api/v1/app/auth/login') {
        final email = requestBody['email_or_phone'] as String;
        final userType = switch (email) {
          'technician@example.com' => 'TECHNICIAN',
          'distributor@example.com' => 'DISTRIBUTOR',
          'customer@example.com' => 'CUSTOMER',
          _ => 'AFFILIATE',
        };
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Login successful.',
            'data': {
              'access_token': 'test-access-token',
              'token_type': 'bearer',
              'user': {
                'id': 42,
                'name': 'Test User',
                'email': email,
                'phone': '+233200000000',
                'user_type': userType,
                'status': 'ACTIVE',
              },
              'affiliate_profile': null,
            },
          }),
          200,
        );
      }

      if (path == '/api/v1/app/auth/forgot-password') {
        return http.Response(
          '{"status":true,"message":"Password reset request submitted."}',
          200,
        );
      }

      if (path == '/api/v1/app/profile' && request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'status': true,
            'data': {
              'name': 'Test User',
              'phone': '+233200000000',
              'gender': 'Male',
              'date_of_birth': '1994-06-12',
            },
          }),
          200,
        );
      }

      if (path == '/api/v1/app/profile' && request.method == 'PATCH') {
        return http.Response(
          '{"status":true,"message":"Profile updated."}',
          200,
        );
      }

      if (path == '/api/v1/app/auth/email/verify' &&
          requestBody['otp'] == '654321') {
        return http.Response(
          '{"detail":"That code is incorrect. Check it and try again."}',
          400,
        );
      }

      if (path.startsWith('/api/v1/app/auth/email/') ||
          path == '/api/v1/app/auth/register') {
        return http.Response(
          '{"status":true,"message":"Request completed."}',
          200,
        );
      }

      return http.Response(
        '{"status":false,"message":"No test response configured for $path."}',
        404,
      );
    }),
    baseUri: Uri.parse('https://api.example.test'),
  );
}
