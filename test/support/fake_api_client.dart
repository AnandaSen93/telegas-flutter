import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/shared/api/api_client.dart';

ApiClient createFakeApiClient({
  bool customerHomepageHasPurchase = false,
  bool customerHomepageHasLatestOrder = false,
  bool customerHomepageHasWaterPurchase = false,
  bool distributorHomepageHasOrder = true,
  void Function(Map<String, dynamic>)? onRefillOrderRequest,
  void Function(Map<String, dynamic>)? onDeliveryAddressRequest,
  void Function(int, Map<String, dynamic>)? onDistributorOrderAcceptRequest,
  void Function(int)? onDistributorOrderRejectRequest,
  void Function(Map<String, dynamic>)? onDistributorTechnicianCreateRequest,
  void Function()? onDistributorTechniciansRequest,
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

  Map<String, Object?> distributorOrderLog({
    required int logId,
    required int id,
    required String orderNumber,
    required String customerName,
    required String deliveryStatus,
    required String orderStatus,
    Map<String, Object?>? technician,
  }) {
    return {
      'log_id': logId,
      'log_status': deliveryStatus.toLowerCase(),
      'logged_at': '2026-12-24T05:07:06',
      'order': {
        'id': id,
        'order_number': orderNumber,
        'order_type': 'REFILL',
        'total_amount': 110,
        'currency': 'GHS',
        'payment_status': 'PAID',
        'order_status': orderStatus,
        'delivery_status': deliveryStatus,
        'delivery_date': '2026-12-25',
        'delivery_slot_id': 7,
        'delivery_time_slot': '10:00 AM - 06:00 PM',
        'delivery_note': 'Call before arrival',
        'distributor_id': 34,
        'technician_id': technician == null ? null : 26,
        'item_summary': {
          'item_name': 'Gas (10 L)',
          'sku': 'PRD-U5VX6F-S10L',
          'quantity': 2,
          'item_count': 1,
        },
        'created_at': '2026-12-24T04:58:46',
        'subtotal': 110,
        'discount_amount': 0,
        'tax_amount': 0,
        'delivery_fee': 0,
        'customer_notes': 'Call before arrival',
        'placed_at': '2026-12-24T04:58:46',
        'accepted_at': '2026-12-24T05:07:06',
        'completed_at': orderStatus == 'COMPLETED'
            ? '2026-12-24T06:00:00'
            : null,
        'items': [
          {
            'id': 337,
            'order_id': id,
            'item_type': 'PRODUCT',
            'item_name': 'Gas (10 L)',
            'sku': 'PRD-U5VX6F-S10L',
            'quantity': 2,
            'unit_price': 55,
            'total_price': 110,
          },
        ],
        'customer_user_id': 18,
        'customer_name': customerName,
        'customer_email': 'customer@example.com',
        'customer_phone': '9876543210',
        'shipping_address': {
          'id': 16,
          'address_type': 'COMMERCIAL',
          'contact_person': customerName,
          'contact_phone': '9876543210',
          'address_line1': '15 Independence Ave',
          'address_line2': 'Apt 4B',
          'city': 'Accra',
          'region': 'Greater Accra',
          'state_region': 'Greater Accra',
          'landmark': 'Near Clock Tower',
          'postal_code': 'GA-100-0001',
          'country': 'Ghana',
        },
      },
      'technician': technician,
    };
  }

  Map<String, Object?> refillSubscription({
    required int subscriptionId,
    required int packageId,
    required String name,
    required String description,
    required String serviceType,
    required int productId,
    required num unitPrice,
    required List<Map<String, Object?>> variations,
  }) {
    return {
      'subscription_id': subscriptionId,
      'subscription_number': 'SUB-${subscriptionId.toString().padLeft(4, '0')}',
      'package_id': packageId,
      'status': 'ACTIVE',
      'package': {
        'name': name,
        'description': description,
        'service_type': serviceType,
      },
      'product': {
        'id': productId,
        'unit_price': unitPrice,
        'currency': 'GHS',
        'variations': variations,
      },
    };
  }

  return ApiClient(
    client: MockClient((request) async {
      final path = request.url.path;
      final isJsonRequest =
          request.headers['content-type']?.startsWith('application/json') ??
          false;
      final requestBody = request.body.isEmpty || !isJsonRequest
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;

      if (path == '/api/v1/app/auth/login') {
        final email = requestBody['email_or_phone'] as String;
        final userType = switch (email) {
          'technician@example.com' => 'TECHNICIAN',
          'distributor@example.com' => 'DISTRIBUTOR',
          'customer@example.com' => 'CUSTOMER',
          'estate@example.com' => 'ESTATE_MANAGER',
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

      if (path == '/api/v1/app/distributor/homepage' &&
          request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Distributor homepage retrieved successfully.',
            'data': {
              'distributor_id': 34,
              'business_name': 'Telegas Test Distributor',
              'today_order_count': 2,
              'pending_order_count': 1,
              'in_transit_order_count': 1,
              'completed_order_count': 2,
              'latest_unassigned_order': distributorHomepageHasOrder
                  ? {
                      'id': 390,
                      'order_number': 'TG-ORD-00390',
                      'order_type': 'REFILL',
                      'total_amount': 20,
                      'currency': 'GHS',
                      'payment_status': 'PAID',
                      'order_status': 'COMPLETED',
                      'delivery_status': 'REQUESTED',
                      'delivery_date': '2026-12-25',
                      'delivery_time_slot': '10:00 AM - 06:00 PM',
                      'item_summary': {
                        'item_name': 'Water (10 L)',
                        'sku': 'PRD-M3UP84-S10L',
                        'quantity': 2,
                        'item_count': 1,
                      },
                      'customer_name': 'Test User',
                      'shipping_address': {
                        'address_line1': 'Estate B15, Cantonments Gardens',
                        'city': 'Accra',
                      },
                    }
                  : null,
            },
          }),
          200,
        );
      }

      if (path == '/api/v1/app/distributor/orders' && request.method == 'GET') {
        final page = int.parse(request.url.queryParameters['page'] ?? '1');
        final logs = <Map<String, Object?>>[
          distributorOrderLog(
            logId: 10,
            id: 359,
            orderNumber: 'TG-ORD-1048',
            customerName: 'Ama Mensah',
            deliveryStatus: 'REQUESTED',
            orderStatus: 'PROCESSING',
          ),
          distributorOrderLog(
            logId: 11,
            id: 358,
            orderNumber: 'TG-ORD-1047',
            customerName: 'Kwame Boateng',
            deliveryStatus: 'ACCEPTED',
            orderStatus: 'PROCESSING',
            technician: {
              'id': 26,
              'user_id': 487,
              'distributor_id': 34,
              'name': 'Telegas Field Technician',
              'email': 'technician@example.com',
              'phone': '+233550000014',
              'employee_code': 'TEC-TEST-01',
              'vehicle_type': 'MOTORCYCLE',
              'availability_status': 'AVAILABLE',
              'status': 'ACTIVE',
            },
          ),
          distributorOrderLog(
            logId: 12,
            id: 357,
            orderNumber: 'TG-ORD-1046',
            customerName: 'Akosua Frimpong',
            deliveryStatus: 'IN_TRANSIT',
            orderStatus: 'PROCESSING',
            technician: {
              'id': 27,
              'user_id': 488,
              'distributor_id': 34,
              'name': 'Field Technician',
              'email': 'field@example.com',
              'phone': '+233550000015',
              'employee_code': 'TEC-TEST-02',
              'vehicle_type': 'MOTORCYCLE',
              'availability_status': 'AVAILABLE',
              'status': 'ACTIVE',
            },
          ),
          distributorOrderLog(
            logId: 13,
            id: 356,
            orderNumber: 'TG-ORD-1045',
            customerName: 'Kojo Antwi',
            deliveryStatus: 'ACCEPTED',
            orderStatus: 'COMPLETED',
          ),
        ];
        for (var index = 5; index <= 20; index++) {
          logs.add(
            distributorOrderLog(
              logId: index + 9,
              id: 400 - index,
              orderNumber:
                  'TG-ORD-${(1048 - index).toString().padLeft(5, '0')}',
              customerName: 'Customer $index',
              deliveryStatus: 'ACCEPTED',
              orderStatus: 'PROCESSING',
            ),
          );
        }
        final pageItems = page == 1
            ? logs
            : [
                distributorOrderLog(
                  logId: 30,
                  id: 300,
                  orderNumber: 'TG-ORD-00300',
                  customerName: 'Page Two Customer',
                  deliveryStatus: 'REQUESTED',
                  orderStatus: 'PROCESSING',
                ),
              ];
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Distributor orders retrieved successfully.',
            'data': {
              'items': pageItems,
              'total': 21,
              'page': page,
              'page_size': 20,
              'total_pages': 2,
            },
          }),
          200,
        );
      }

      final distributorOrderAccept = RegExp(
        r'^/api/v1/app/distributor/orders/(\d+)/accept$',
      ).firstMatch(path);
      if (distributorOrderAccept != null && request.method == 'POST') {
        onDistributorOrderAcceptRequest?.call(
          int.parse(distributorOrderAccept.group(1)!),
          requestBody,
        );
        return http.Response(
          '{"status":true,"message":"Order accepted and technician assigned."}',
          200,
        );
      }

      final distributorOrderReject = RegExp(
        r'^/api/v1/app/distributor/orders/(\d+)/reject$',
      ).firstMatch(path);
      if (distributorOrderReject != null && request.method == 'POST') {
        onDistributorOrderRejectRequest?.call(
          int.parse(distributorOrderReject.group(1)!),
        );
        return http.Response(
          '{"status":true,"message":"Order rejected successfully."}',
          200,
        );
      }

      if (path == '/api/v1/app/distributor/technicians' &&
          request.method == 'GET') {
        onDistributorTechniciansRequest?.call();
        final page = int.parse(request.url.queryParameters['page'] ?? '1');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Distributor technicians retrieved successfully.',
            'data': {
              'items': page == 1
                  ? [
                      {
                        'id': 26,
                        'user_id': 487,
                        'distributor_id': 34,
                        'distributor_name': 'Telegas Test Distributor',
                        'name': 'Telegas Field Technician',
                        'email': 'telegas-technician@yopmail.com',
                        'phone': '+233550000014',
                        'employee_code': 'TEC-TEST-01',
                        'vehicle_type': 'MOTORCYCLE',
                        'vehicle_registration_no': 'GT-TEST-26',
                        'availability_status': 'AVAILABLE',
                        'status': 'ACTIVE',
                        'current_latitude': null,
                        'current_longitude': null,
                        'last_location_update': null,
                        'created_at': '2026-12-10T05:17:19',
                        'updated_at': '2026-12-10T05:29:03',
                        'active_jobs': 0,
                        'completed_jobs': 0,
                        'overdue_jobs': 0,
                        'current_workload': 0,
                      },
                    ]
                  : [],
              'total': 1,
              'page': page,
              'page_size': 50,
              'total_pages': 1,
            },
          }),
          200,
        );
      }

      if (path == '/api/v1/app/distributor/technicians' &&
          request.method == 'POST') {
        onDistributorTechnicianCreateRequest?.call(
          Map<String, dynamic>.from(jsonDecode(request.body) as Map),
        );
        return http.Response(
          '{"status":true,"message":"Technician added successfully."}',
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

      if (path == '/api/v1/app/delivery-timeslots' && request.method == 'GET') {
        final date = DateTime.parse(request.url.queryParameters['date']!);
        final today = DateTime.now();
        final tomorrow = DateTime(today.year, today.month, today.day + 1);
        final isTomorrow =
            date.year == tomorrow.year &&
            date.month == tomorrow.month &&
            date.day == tomorrow.day;
        const weekdays = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
        final slotId = isTomorrow ? 7 : 8;
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Available delivery timeslots retrieved successfully.',
            'data': {
              'date': request.url.queryParameters['date'],
              'day': weekdays[date.weekday - 1],
              'day_enabled': true,
              'slots': [
                {
                  'id': slotId,
                  'delivery_day_id': 5,
                  'start_time': isTomorrow ? '10:00:00' : '09:00:00',
                  'end_time': isTomorrow ? '18:00:00' : '12:00:00',
                  'label': isTomorrow
                      ? '10:00 AM - 06:00 PM'
                      : '09:00 AM - 12:00 PM',
                  'status': true,
                },
                {
                  'id': 99,
                  'delivery_day_id': 5,
                  'start_time': '00:00:00',
                  'end_time': '00:00:00',
                  'label': 'Unavailable slot',
                  'status': false,
                },
              ],
            },
          }),
          200,
        );
      }

      if (path == '/api/v1/app/refill/order' && request.method == 'POST') {
        onRefillOrderRequest?.call(requestBody);
        return http.Response(
          '{"status":true,"message":"Refill order created successfully."}',
          200,
        );
      }

      if (path == '/api/v1/app/customer/address' && request.method == 'PUT') {
        onDeliveryAddressRequest?.call(requestBody);
        return http.Response(
          '{"status":true,"message":"Customer address updated successfully."}',
          200,
        );
      }

      if (path == '/api/v1/app/refill' && request.method == 'GET') {
        final items = <Map<String, Object?>>[
          if (customerHomepageHasPurchase && customerHomepageHasWaterPurchase)
            refillSubscription(
              subscriptionId: 94,
              packageId: 27,
              name: 'Water',
              description:
                  'Stay informed about your water supply and tank levels.',
              serviceType: 'WATER',
              productId: 59,
              unitPrice: 8,
              variations: [
                {
                  'id': 69,
                  'label': '10 L',
                  'price_adjustment': 2,
                  'effective_price': 10,
                },
                {
                  'id': 70,
                  'label': '12 L',
                  'price_adjustment': 5,
                  'effective_price': 13,
                },
                {
                  'id': 71,
                  'label': '18 L',
                  'price_adjustment': 10,
                  'effective_price': 18,
                },
              ],
            ),
          if (customerHomepageHasPurchase) ...[
            refillSubscription(
              subscriptionId: 45,
              packageId: 26,
              name: 'Gas',
              description: 'Connected gas monitoring.',
              serviceType: 'GAS',
              productId: 58,
              unitPrice: 50,
              variations: [
                {
                  'id': 66,
                  'label': '10 L',
                  'price_adjustment': 5,
                  'effective_price': 55,
                },
              ],
            ),
            refillSubscription(
              subscriptionId: 46,
              packageId: 28,
              name: 'Gas + Water',
              description: 'Combined gas and water monitoring.',
              serviceType: 'GAS_WATER',
              productId: 57,
              unitPrice: 50,
              variations: [
                {
                  'id': 68,
                  'label': '15 L',
                  'price_adjustment': 10,
                  'effective_price': 60,
                },
              ],
            ),
          ],
        ];
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Subscribed refill packages retrieved successfully.',
            'data': {
              'has_active_subscription': items.isNotEmpty,
              'active_count': items.length,
              'items': items,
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
                      if (customerHomepageHasWaterPurchase)
                        {
                          'package_id': 29,
                          'name': 'Water',
                          'description': 'Water monitoring.',
                          'price': 349,
                          'currency': 'GHS',
                          'billing_cycle': 'MONTHLY',
                          'service_type': 'WATER',
                          'service_name': 'Water',
                          'included_services': ['Supply level alerts'],
                          'subscription_id': 47,
                          'status': 'ACTIVE',
                          'days_remaining': 25,
                          'iot_device': null,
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
