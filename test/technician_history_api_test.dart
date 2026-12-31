import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/shared/models/job_status.dart';
import 'package:telegas/views/shared/api/api_client.dart';
import 'package:telegas/views/technician/history/technician_history_api.dart';

void main() {
  test(
    'technician history request parses completed paginated orders',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/technician/history');
        expect(request.url.queryParameters, {'page': '1', 'page_size': '20'});
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Technician order history retrieved successfully.',
            'data': {
              'items': [
                {
                  'id': 328,
                  'order_number': 'TG-ORD-00328',
                  'order_type': 'REFILL',
                  'total_amount': 110,
                  'currency': 'GHS',
                  'payment_status': 'PAID',
                  'order_status': 'COMPLETED',
                  'delivery_status': 'COMPLETED',
                  'delivery_date': '2026-12-25',
                  'delivery_time_slot': '10:00 AM - 06:00 PM',
                  'delivery_note': null,
                  'item_summary': {
                    'item_name': 'Gas (10 L)',
                    'sku': 'PRD-U5VX6F-S10L',
                    'quantity': 2,
                    'item_count': 1,
                  },
                  'customer_notes': 'Call before arrival',
                  'completed_at': '2026-12-23T07:12:28',
                  'customer_name': 'John Doe',
                  'customer_email': 'john@example.com',
                  'customer_phone': '9876543210',
                  'shipping_address': {
                    'address_line1': '15 Independence Ave',
                    'address_line2': 'Apt 4B',
                    'city': 'Accra',
                    'region': 'Greater Accra',
                    'postal_code': 'GA-100-0001',
                    'country': 'Ghana',
                  },
                  'distributor': {'business_name': 'Telegas Test Distributor'},
                },
                {
                  'id': 297,
                  'order_number': 'TG-ORD-00297',
                  'order_type': 'SUBSCRIPTION',
                  'total_amount': 469,
                  'currency': 'GHS',
                  'payment_status': 'PAID',
                  'order_status': 'COMPLETED',
                  'delivery_status': 'COMPLETED',
                  'delivery_date': null,
                  'delivery_time_slot': null,
                  'delivery_note': null,
                  'item_summary': {
                    'item_name': 'Gas',
                    'sku': 'gas',
                    'quantity': 1,
                    'item_count': 1,
                  },
                  'customer_notes': '',
                  'completed_at': '2026-12-23T05:12:57',
                  'customer_name': 'John Doe',
                  'shipping_address': {
                    'address_line1': '15 Independence Ave',
                    'city': 'Accra',
                    'region': 'Greater Accra',
                  },
                },
              ],
              'total': 2,
              'page': 1,
              'page_size': 20,
              'total_pages': 1,
            },
          }),
          200,
        );
      });
      addTearDown(client.close);
      final api = TechnicianHistoryApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final page = await api.getHistory(accessToken: 'session-token');

      expect(page.total, 2);
      expect(page.items, hasLength(2));
      expect(page.items.first.jobStatus, JobStatus.completed);
      expect(page.items.first.itemSummary.quantity, 2);
      expect(page.items.first.deliveryNote, isNull);
      expect(page.items.last.orderType, 'SUBSCRIPTION');
      expect(page.items.last.deliveryDate, isNull);
      expect(page.items.last.deliveryTimeSlot, isNull);
      expect(page.items.last.distributorName, isNull);
    },
  );
}
