import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/shared/api/api_client.dart';
import 'package:telegas/views/shared/api/api_exception.dart';
import 'package:telegas/views/initial_pages/login/login_api.dart';
import 'package:telegas/views/initial_pages/register/register_api.dart';
import 'package:telegas/views/initial_pages/otp_verification/otp_verification_api.dart';
import 'package:telegas/views/customer/home/customer_home_api.dart';
import 'package:telegas/views/customer/home/customer_home_provider.dart';
import 'package:telegas/views/customer/orders/customer_orders_api.dart';
import 'package:telegas/views/customer/profile/customer_api.dart';
import 'package:telegas/views/distributor/profile/distributor_api.dart';
import 'package:telegas/views/shared/profile/profile_api.dart';

void main() {
  test(
    'customer homepage fetch parses packages and device telemetry',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/customer/homepage');
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Customer homepage packages retrieved successfully.',
            'data': {
              'purchased': [
                {
                  'package_id': 26,
                  'name': 'Gas',
                  'description': 'Gas monitoring.',
                  'price': 469,
                  'currency': 'GHS',
                  'billing_cycle': 'MONTHLY',
                  'service_type': 'GAS',
                  'service_name': 'Gas',
                  'included_services': ['Low-gas alerts'],
                  'status': 'ACTIVE',
                  'days_remaining': 31,
                  'iot_device': {
                    'id': 18,
                    'mopeka_device_id': '18944',
                    'name': 'Kojo-LPG1',
                    'mac_address': 'c3:cb:53:17:99:5d',
                    'location': {'address': 'Accra, Ghana'},
                    'telemetry': {
                      'battery_voltage': 2.97,
                      'battery_status': 'MODERATE',
                      'signal_quality_percent': 100,
                      'quality_threshold': 20,
                      'calculated_percentage': 10.74,
                      'raw_level_cm': 8.65,
                      'reading_timestamp': '2026-12-15T11:59:33+00:00',
                    },
                  },
                },
              ],
              'not_purchased': [
                {
                  'package_id': 27,
                  'name': 'Water',
                  'description': 'Water monitoring.',
                  'price': 349,
                  'currency': 'GHS',
                  'billing_cycle': 'MONTHLY',
                  'service_type': 'WATER',
                  'service_name': 'Water',
                  'included_services': ['Supply level alerts'],
                },
              ],
              'latest_order': {
                'id': 95,
                'order_number': 'TG-ORD-00095',
                'order_type': 'SUBSCRIPTION',
                'total_amount': 349,
                'currency': 'GHS',
                'payment_status': 'PAID',
                'order_status': 'COMPLETED',
                'delivery_status': 'COMPLETED',
                'delivery_note':
                    'Backfilled existing pre-migration order as COMPLETED',
                'distributor_id': null,
                'technician_id': null,
                'item_summary': {
                  'item_name': 'Water',
                  'sku': 'water',
                  'quantity': 1,
                  'item_count': 1,
                },
                'created_at': '2026-12-17T05:05:09',
              },
            },
          }),
          200,
        );
      });
      final api = CustomerHomeApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final response = await api.getHomepage(accessToken: 'session-token');

      expect(response.purchased.single.serviceName, 'Gas');
      expect(response.purchased.single.formattedPrice, 'GH¢ 469');
      expect(response.purchased.single.device?.id, '18944');
      expect(
        response.purchased.single.device?.remainingPercentage,
        closeTo(10.74, 0.001),
      );
      expect(response.purchased.single.device?.batteryVoltage, '2.97 V');
      expect(response.notPurchased.single.name, 'Water');
      expect(response.latestOrder?.orderNumber, 'TG-ORD-00095');
      expect(response.latestOrder?.formattedTotal, 'GH¢ 349');
      expect(response.latestOrder?.itemSummary.itemName, 'Water');
      client.close();
    },
  );

  test(
    'customer orders fetch uses the authenticated orders endpoint',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/orders');
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Customer orders retrieved successfully.',
            'data': {
              'items': [
                {
                  'id': 95,
                  'order_number': 'TG-ORD-00095',
                  'order_status': 'COMPLETED',
                  'delivery_status': 'COMPLETED',
                  'item_summary': {
                    'item_name': 'Water',
                    'sku': 'water',
                    'quantity': 1,
                    'item_count': 1,
                  },
                },
              ],
              'total': 1,
            },
          }),
          200,
        );
      });
      final api = CustomerOrdersApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final orders = await api.getOrders(accessToken: 'session-token');

      expect(orders.single.id, 'TG-ORD-00095');
      expect(orders.single.productName, 'Water');
      expect(orders.single.statusLabel, 'Completed');
      client.close();
    },
  );

  test(
    'MAC assignment sends address and subscription with bearer auth',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/app/iot/devices/assign');
        expect(request.headers['authorization'], 'Bearer session-token');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'mac_address': 'c3:cb:53:17:99:5d',
          'subscription_id': 1,
        });
        return http.Response(
          '{"status":true,"message":"Device assigned successfully."}',
          200,
        );
      });
      final api = CustomerHomeApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await api.assignIotDevice(
        macAddress: 'c3:cb:53:17:99:5d',
        subscriptionId: 1,
        accessToken: 'session-token',
      );
      client.close();
    },
  );

  test('MAC assignment reloads customer homepage after success', () async {
    var homepageRequestCount = 0;
    final client = MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer session-token');
      if (request.url.path == '/api/v1/app/customer/homepage') {
        expect(request.method, 'GET');
        homepageRequestCount++;
        return http.Response(
          jsonEncode({
            'status': true,
            'data': {
              'purchased': [
                {
                  'package_id': 26,
                  'name': 'Gas',
                  'description': 'Gas monitoring.',
                  'price': 469,
                  'currency': 'GHS',
                  'billing_cycle': 'MONTHLY',
                  'service_type': 'GAS',
                  'service_name': 'Gas',
                  'included_services': [],
                  'subscription_id': 1,
                  'iot_device': null,
                },
              ],
              'not_purchased': [],
            },
          }),
          200,
        );
      }

      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/app/iot/devices/assign');
      expect(jsonDecode(request.body), {
        'mac_address': 'c3:cb:53:17:99:5d',
        'subscription_id': 1,
      });
      return http.Response('{"status":true}', 200);
    });
    final api = CustomerHomeApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );
    final provider = CustomerHomeProvider();

    await provider.loadHomepage(api, accessToken: 'session-token');
    expect(provider.latestOrder, isNull);
    await provider.assignMacAddress(
      api,
      packageKey: '1',
      macAddress: 'c3:cb:53:17:99:5d',
      accessToken: 'session-token',
    );

    expect(homepageRequestCount, 2);
    expect(provider.selectedMacAddress, 'c3:cb:53:17:99:5d');
    client.close();
  });

  group('ApiClient', () {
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
      final logs = <String>[];
      final client = MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer abcd1234wxyz');
        return http.Response(
          '{"access_token":"sensitive-response-token","name":"Example"}',
          200,
        );
      });

      try {
        await runZoned(
          () =>
              ApiClient(
                client: client,
                baseUri: Uri.parse('https://api.example.com'),
              ).get(
                '/api/v1/debug',
                queryParameters: {'api_token': 'sensitive-query-token'},
                accessToken: 'abcd1234wxyz',
              ),
          zoneSpecification: ZoneSpecification(
            print: (_, _, _, line) => logs.add(line),
          ),
        );
      } finally {
        client.close();
      }

      final output = logs.join('\n');
      expect(output, contains('GET https://api.example.com/api/v1/debug'));
      expect(output, contains('Bearer abcd...wxyz'));
      expect(output, contains('"Request parameters":'));
      expect(output, contains('"Response parameters":'));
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
        final api = LoginApi(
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

    test('change password sends authenticated password fields', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/app/auth/change-password');
        expect(request.headers['authorization'], 'Bearer session-token');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'current_password': 'current-pass',
          'new_password': 'new-password',
          'confirm_password': 'new-password',
        });
        return http.Response(
          '{"status":true,"message":"Password changed successfully."}',
          200,
        );
      });
      final api = LoginApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final response = await api.changePassword(
        accessToken: 'session-token',
        currentPassword: 'current-pass',
        newPassword: 'new-password',
        confirmPassword: 'new-password',
      );

      expect(response['message'], 'Password changed successfully.');
      client.close();
    });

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
      final api = LoginApi(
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
        final api = LoginApi(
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
        expect(request.url.path, '/protected');
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response('{"data":{}}', 200);
      });
      final apiClient = ApiClient(
        client: client,
        baseUri: Uri.parse('https://api.example.com'),
      );
      await apiClient.get('/protected', accessToken: 'session-token');
      client.close();
    });

    test('profile update sends multipart PATCH fields', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/app/profile');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data; boundary='),
        );
        expect(request.headers['authorization'], 'Bearer session-token');
        expect(request.body, contains('Kwame Mensah'));
        expect(request.body, contains('1992-04-15'));
        expect(request.body, contains('14 Independence Avenue'));
        expect(request.body, contains('remove_avatar'));
        return http.Response(
          '{"status":true,"message":"Profile updated successfully.","data":{}}',
          200,
        );
      });
      final api = ProfileApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await api.updateProfile(
        accessToken: 'session-token',
        name: 'Kwame Mensah',
        phone: '+233240001122',
        alternatePhone: '+233201234567',
        gender: 'Male',
        dateOfBirth: '1992-04-15',
        addressType: 'RESIDENTIAL',
        addressLine1: '14 Independence Avenue',
        addressLine2: 'Apt 4B',
        landmark: 'Near Osu Night Market',
        city: 'Accra',
        stateRegion: 'Greater Accra',
        postalCode: 'GA-000-0045',
        country: 'Ghana',
      );
      client.close();
    });

    test('profile update can omit address fields', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.body, isNot(contains('address_line1')));
        expect(request.body, isNot(contains('address_type')));
        expect(request.body, isNot(contains('postal_code')));
        return http.Response(
          '{"status":true,"message":"Profile updated successfully."}',
          200,
        );
      });
      final api = ProfileApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await api.updateProfile(
        accessToken: 'session-token',
        name: 'Technician User',
        phone: '+233240001122',
        includeAddress: false,
      );
      client.close();
    });

    test('profile fetch parses common and role profile data', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/profile');
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Profile fetched successfully.',
            'data': {
              'id': 310,
              'name': 'Test User',
              'email': 'testusertelegas@yopmail.com',
              'phone': '9832145679',
              'date_of_birth': '2001-12-14',
              'gender': 'Male',
              'user_type': 'CUSTOMER',
              'status': 'ACTIVE',
              'avatar': '/storage/avatars/test-user.jpg',
              'avatar_url': null,
              'addresses': [
                {
                  'address_line1': 'Test address',
                  'address_line2': 'Apt 4B',
                  'city': 'Unknown',
                  'state_region': 'Greater Accra',
                  'postal_code': '00000',
                  'country': 'Ghana',
                  'landmark': 'Near Osu Night Market',
                  'is_default': true,
                },
              ],
              'customer_profile': {'devices': []},
            },
          }),
          200,
        );
      });
      final api = ProfileApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final response = await api.getProfile(accessToken: 'session-token');

      expect(response.data.id, 310);
      expect(response.data.name, 'Test User');
      expect(response.data.phone, '9832145679');
      expect(response.data.gender, 'Male');
      expect(response.data.addresses.single.addressLine1, 'Test address');
      expect(response.data.addresses.single.addressLine2, 'Apt 4B');
      expect(response.data.addresses.single.postalCode, '00000');
      expect(response.data.addresses.single.landmark, 'Near Osu Night Market');
      expect(response.data.addresses.single.country, 'Ghana');
      expect(
        response.data.avatarUrl,
        'https://api.example.com/storage/avatars/test-user.jpg',
      );
      expect(response.data.raw['customer_profile'], isA<Map>());
      client.close();
    });

    test('non-success responses preserve status and backend message', () async {
      final client = MockClient(
        (_) async => http.Response('{"detail":"Authentication required"}', 401),
      );
      final apiClient = ApiClient(
        client: client,
        baseUri: Uri.parse('https://api.example.com'),
      );
      await expectLater(
        apiClient.get('/protected'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having(
                (error) => error.toString(),
                'display message',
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
        final apiClient = ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        );
        final registerApi = RegisterApi(apiClient);
        final otpApi = OtpVerificationApi(apiClient);
        final loginApi = LoginApi(apiClient);
        final distributorApi = DistributorApi(apiClient);
        final customerApi = CustomerApi(apiClient);
        const token = 'test-access-token';
        const body = <String, Object?>{'name': 'Test'};

        await registerApi.sendPreRegistrationEmailVerification(
          email: 'test@example.com',
        );
        await otpApi.resendEmailVerification(email: 'test@example.com');
        await otpApi.verifyEmail(email: 'test@example.com', otp: '123456');
        await registerApi.getAffiliatePartnerTypes();
        await registerApi.register(
          name: 'Test',
          email: 'test@example.com',
          phone: '+233200000000',
          password: 'password',
          confirmPassword: 'password',
          userType: 'CUSTOMER',
          termsAccepted: true,
        );
        await loginApi.login(
          emailOrPhone: 'test@example.com',
          password: 'password',
        );
        await loginApi.sendOtp(
          roleId: 8,
          email: 'test@example.com',
          password: 'password',
        );
        await loginApi.verifyOtp(email: 'test@example.com', otp: '123456');
        await loginApi.forgotPassword(email: 'test@example.com');
        await loginApi.changePassword(
          accessToken: token,
          currentPassword: 'current-password',
          newPassword: 'new-password',
          confirmPassword: 'new-password',
        );
        await distributorApi.list(accessToken: token);
        await distributorApi.get(distributorId: 7, accessToken: token);
        await distributorApi.getNearby(accessToken: token);
        await customerApi.create(accessToken: token, body: body);
        await customerApi.list(accessToken: token);
        await customerApi.get(customerId: 12, accessToken: token);
        await customerApi.update(
          customerId: 12,
          accessToken: token,
          body: body,
        );
        await customerApi.replace(
          customerId: 12,
          accessToken: token,
          body: body,
        );
        await registerApi.getRoles();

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
          'GET /api/v1/app/distributors',
          'GET /api/v1/app/distributors/7',
          'GET /api/v1/app/distributors/nearby',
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

    test('401 responses invoke the forbidden-session callback', () async {
      var forbiddenCallbackCalled = false;
      final client = MockClient(
        (_) async => http.Response('{"detail":"Unauthorized"}', 401),
      );
      final apiClient = ApiClient(
        client: client,
        baseUri: Uri.parse('https://api.example.com'),
        onForbidden: () async {
          forbiddenCallbackCalled = true;
        },
      );
      await expectLater(
        apiClient.get('/protected'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
      expect(forbiddenCallbackCalled, isTrue);
      client.close();
    });
  });
}
