import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/shared/api/api_client.dart';

ApiClient createFakeApiClient({
  bool customerHomepageHasPurchase = false,
  bool customerHomepageHasLatestOrder = false,
}) {
  Map<String, Object?> fakeOrder(
    int id,
    String orderNumber,
    String itemName,
    String status,
  ) {
    return {
      'id': id,
      'order_number': orderNumber,
      'order_type': 'SUBSCRIPTION',
      'total_amount': 349,
      'currency': 'GHS',
      'payment_status': 'PAID',
      'order_status': status,
      'delivery_status': status,
      'item_summary': {
        'item_name': itemName,
        'sku': itemName.toLowerCase().replaceAll(' ', '-'),
        'quantity': 1,
        'item_count': 1,
      },
      'created_at': '2026-12-17T05:05:09',
    };
  }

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

      if (path == '/api/v1/app/auth/change-password') {
        return http.Response(
          '{"status":true,"message":"Password changed successfully."}',
          200,
        );
      }

      if (path == '/api/v1/app/profile' && request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'status': true,
            'data': {
              'name': 'Test User',
              'email': 'test@example.com',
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

      if (path == '/api/v1/app/orders' && request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Customer orders retrieved successfully.',
            'data': {
              'items': [
                fakeOrder(1001, 'TG-ORD-1001', '250 Gal', 'ON_THE_WAY'),
                fakeOrder(1002, 'TG-ORD-1002', 'Water Supply', 'ACCEPTED'),
                fakeOrder(1003, 'TG-ORD-1003', 'Water Supply', 'REQUESTED'),
                fakeOrder(996, 'TG-ORD-0996', '250 Gal', 'COMPLETED'),
              ],
              'total': 4,
            },
          }),
          200,
        );
      }

      if (path == '/api/v1/app/customer/homepage' && request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Customer homepage packages retrieved successfully.',
            'data': {
              'purchased': customerHomepageHasPurchase
                  ? [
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
                        'subscription_id': 45,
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
                      {
                        'package_id': 28,
                        'name': 'Gas + Water',
                        'description': 'Combined gas and water monitoring.',
                        'price': 749,
                        'currency': 'GHS',
                        'billing_cycle': 'MONTHLY',
                        'service_type': 'GAS_WATER',
                        'service_name': 'Gas + Water',
                        'included_services': ['Combined utility alerts'],
                        'subscription_id': 46,
                        'status': 'ACTIVE',
                        'days_remaining': 20,
                        'iot_device': {
                          'id': 19,
                          'mopeka_device_id': '20000',
                          'name': 'Combined-Utility',
                          'mac_address': null,
                          'location': {'address': 'Tema, Ghana'},
                          'telemetry': {
                            'battery_voltage': 3.1,
                            'battery_status': 'GOOD',
                            'signal_quality_percent': 85,
                            'quality_threshold': 20,
                            'calculated_percentage': 80,
                            'raw_level_cm': 44.5,
                            'reading_timestamp': '2026-12-15T12:30:00+00:00',
                          },
                        },
                      },
                    ]
                  : [],
              'not_purchased': [
                {
                  'package_id': 27,
                  'name': 'Water',
                  'description':
                      'Stay informed about your water supply and tank levels.',
                  'price': 349,
                  'currency': 'GHS',
                  'billing_cycle': 'MONTHLY',
                  'service_type': 'WATER',
                  'service_name': 'Water',
                  'included_services': [
                    'Smart tank monitoring',
                    'Supply level alerts',
                    'Water delivery requests',
                  ],
                },
              ],
              'latest_order': customerHomepageHasLatestOrder
                  ? {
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
                    }
                  : null,
            },
          }),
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
