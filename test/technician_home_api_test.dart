import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/shared/models/job_status.dart';
import 'package:telegas/views/shared/api/api_client.dart';
import 'package:telegas/views/technician/home/technician_home_api.dart';

void main() {
  test(
    'technician homepage fetch parses dashboard metrics and orders',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/technician/homepage');
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Technician homepage retrieved successfully.',
            'data': {
              'technician_id': 26,
              'employee_code': 'TEC-TEST-01',
              'distributor_id': 34,
              'assigned_pending_order_count': 1,
              'accepted_order_count': 1,
              'completed_order_count': 2,
              'orders': [
                {
                  'id': 359,
                  'order_number': 'TG-ORD-00359',
                  'order_type': 'REFILL',
                  'order_status': 'COMPLETED',
                  'delivery_status': 'ACCEPTED',
                  'delivery_date': '2026-12-25',
                  'delivery_time_slot': '10:00 AM - 06:00 PM',
                  'delivery_note':
                      'Accepted by distributor and assigned to technician',
                  'item_summary': {
                    'item_name': 'Gas (10 L)',
                    'sku': 'PRD-U5VX6F-S10L',
                    'quantity': 2,
                    'item_count': 1,
                  },
                  'customer_name': 'John Doe',
                  'customer_notes': 'Call before arrival',
                  'shipping_address': {
                    'address_line1': '15 Independence Ave',
                    'city': 'Accra',
                    'state_region': 'Greater Accra',
                  },
                },
              ],
            },
          }),
          200,
        );
      });
      addTearDown(client.close);
      final api = TechnicianHomeApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final homepage = await api.getHomepage(accessToken: 'session-token');

      expect(homepage.technicianId, 26);
      expect(homepage.employeeCode, 'TEC-TEST-01');
      expect(homepage.distributorId, 34);
      expect(homepage.assignedPendingOrderCount, 1);
      expect(homepage.acceptedOrderCount, 1);
      expect(homepage.completedOrderCount, 2);
      expect(homepage.orders, hasLength(1));
      expect(homepage.orders.single.status, JobStatus.accepted);
      expect(homepage.orders.single.orderNumber, 'TG-ORD-00359');
      expect(homepage.orders.single.address, '15 Independence Ave, Accra');
      expect(homepage.orders.single.instructions, contains('assigned'));
    },
  );
}
