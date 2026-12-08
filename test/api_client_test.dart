import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/shared/network/api_client.dart';
import 'package:telegas/shared/network/api_exception.dart';
import 'package:telegas/shared/network/app_api.dart';

void main() {
  group('AppApi', () {
    test('success response messages are forwarded for toast display', () async {
      final messages = <String>[];
      final client = MockClient((request) async {
        return http.Response(
          request.url.path.endsWith('/failed')
              ? '{"status":false,"message":"Denied"}'
              : '{"status":true,"message":"Saved."}',
          200,
        );
      });
      final apiClient = ApiClient(
        client: client,
        baseUri: Uri.parse('https://api.example.com'),
        onSuccessMessage: messages.add,
      );

      await apiClient.get('/success');
      await apiClient.get('/failed');

      expect(messages, ['Saved.']);
      client.close();
    });

    test('debug logs API details while redacting credentials', () async {
      final previousDebugPrint = debugPrint;
      final logs = <String>[];
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      final client = MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer abcd1234wxyz');
        return http.Response(
          '{"access_token":"sensitive-response-token","name":"Example"}',
          200,
        );
      });

      try {
        await ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ).get(
          '/api/v1/debug',
          queryParameters: {'api_token': 'sensitive-query-token'},
          accessToken: 'abcd1234wxyz',
        );
      } finally {
        debugPrint = previousDebugPrint;
        client.close();
      }

      final output = logs.join('\n');
      expect(output, contains('GET https://api.example.com/api/v1/debug'));
      expect(output, contains('Bearer abcd...wxyz'));
      expect(output, contains('Request parameters:'));
      expect(output, contains('Response parameters:'));
      expect(output, contains('Example'));
      expect(output, contains('[REDACTED]'));
      expect(output, isNot(contains('sensitive-query-token')));
      expect(output, isNot(contains('sensitive-response-token')));
    });

    test(
      'forgot password sends the documented email to the configured path',
      () async {
        final client = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/app/auth/forgot-password');
          expect(request.headers['content-type'], 'application/json');
          expect(jsonDecode(request.body), {'email': 'person@example.com'});
          return http.Response('{"ok":true}', 200);
        });
        final api = AppApi(
          ApiClient(
            client: client,
            baseUri: Uri.parse('https://api.example.com'),
          ),
        );

        expect(await api.forgotPassword(email: 'person@example.com'), {
          'ok': true,
        });
        client.close();
      },
    );

    test('login parses the token and role from the server response', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/app/auth/login');
        expect(jsonDecode(request.body), {
          'email_or_phone': 'test@example.com',
          'password': 'password',
        });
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
                'email': 'test@example.com',
                'phone': '+233200000000',
                'user_type': 'CUSTOMER',
                'status': 'ACTIVE',
              },
              'affiliate_profile': null,
            },
          }),
          200,
        );
      });
      final api = AppApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final response = await api.login(
        emailOrPhone: 'test@example.com',
        password: 'password',
      );

      expect(response.data.accessToken, 'test-access-token');
      expect(response.data.tokenType, 'bearer');
      expect(response.data.user.userType, 'CUSTOMER');
      client.close();
    });

    test(
      'login treats a false status envelope as an authentication error',
      () async {
        final client = MockClient(
          (_) async => http.Response(
            '{"status":false,"message":"Invalid credentials"}',
            200,
          ),
        );
        final api = AppApi(
          ApiClient(
            client: client,
            baseUri: Uri.parse('https://api.example.com'),
          ),
        );

        await expectLater(
          api.login(emailOrPhone: 'test@example.com', password: 'bad-password'),
          throwsA(
            isA<ApiException>().having(
              (error) => error.message,
              'message',
              'Invalid credentials',
            ),
          ),
        );
        client.close();
      },
    );

    test('authenticated requests attach the bearer token', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/app/profile');
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response('{"data":{}}', 200);
      });
      final api = AppApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await api.getProfile(accessToken: 'session-token');
      client.close();
    });

    test('non-success responses preserve status and backend message', () async {
      final client = MockClient(
        (_) async => http.Response('{"detail":"Authentication required"}', 401),
      );
      final api = AppApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await expectLater(
        api.getProfile(accessToken: 'expired-token'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having(
                (error) => error.message,
                'message',
                'Authentication required',
              ),
        ),
      );
      client.close();
    });

    test(
      'all documented app operations use their endpoint and method',
      () async {
        final calls = <String>[];
        final client = MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          if (request.url.path == '/api/v1/app/auth/login') {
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
                    'email': 'test@example.com',
                    'phone': '+233200000000',
                    'user_type': 'CUSTOMER',
                    'status': 'ACTIVE',
                  },
                  'affiliate_profile': null,
                },
              }),
              200,
            );
          }
          return http.Response('{"status":true,"message":"OK"}', 200);
        });
        final api = AppApi(
          ApiClient(
            client: client,
            baseUri: Uri.parse('https://api.example.com'),
          ),
        );
        const token = 'test-access-token';
        const body = <String, Object?>{'name': 'Test'};

        await api.sendPreRegistrationEmailVerification(
          email: 'test@example.com',
        );
        await api.resendPreRegistrationEmailVerification(
          email: 'test@example.com',
        );
        await api.verifyPreRegistrationEmail(
          email: 'test@example.com',
          otp: '123456',
        );
        await api.getAffiliatePartnerTypes();
        await api.register(body: body);
        await api.login(emailOrPhone: 'test@example.com', password: 'password');
        await api.sendLoginOtp(
          roleId: 8,
          email: 'test@example.com',
          password: 'password',
        );
        await api.verifyLoginOtp(email: 'test@example.com', otp: '123456');
        await api.forgotPassword(email: 'test@example.com');
        await api.changePassword(accessToken: token, body: body);
        await api.getProfile(accessToken: token);
        await api.updateProfile(accessToken: token, body: body);
        await api.replaceProfile(accessToken: token, body: body);
        await api.listDistributors(accessToken: token);
        await api.getDistributor(distributorId: 7, accessToken: token);
        await api.getNearbyDistributors(accessToken: token);
        await api.getAffiliateProfile(accessToken: token);
        await api.createCustomer(accessToken: token, body: body);
        await api.listCustomers(accessToken: token);
        await api.getCustomer(customerId: 12, accessToken: token);
        await api.updateCustomer(
          customerId: 12,
          accessToken: token,
          body: body,
        );
        await api.replaceCustomer(
          customerId: 12,
          accessToken: token,
          body: body,
        );
        await api.getRoles();

        expect(calls, [
          'POST /api/v1/app/auth/email/send-verification',
          'POST /api/v1/app/auth/email/resend-verification',
          'POST /api/v1/app/auth/email/verify',
          'GET /api/v1/app/auth/affiliate/partner-types',
          'POST /api/v1/app/auth/register',
          'POST /api/v1/app/auth/login',
          'POST /api/v1/app/auth/send-otp',
          'POST /api/v1/app/auth/verify-otp',
          'POST /api/v1/app/auth/forgot-password',
          'POST /api/v1/app/auth/change-password',
          'GET /api/v1/app/profile',
          'PATCH /api/v1/app/profile',
          'PUT /api/v1/app/profile',
          'GET /api/v1/app/distributors',
          'GET /api/v1/app/distributors/7',
          'GET /api/v1/app/distributors/nearby',
          'GET /api/v1/app/affiliate/profile',
          'POST /api/v1/app/customers',
          'GET /api/v1/app/customers',
          'GET /api/v1/app/customers/12',
          'PATCH /api/v1/app/customers/12',
          'PUT /api/v1/app/customers/12',
          'GET /api/v1/app/roles',
        ]);
        client.close();
      },
    );
  });
}
