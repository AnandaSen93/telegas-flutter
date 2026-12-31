import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/shared/models/job_status.dart';
import 'package:telegas/views/shared/api/api_client.dart';
import 'package:telegas/views/technician/jobs/technician_orders_api.dart';

void main() {
  test('technician orders request parses paginated order details', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/app/technician/orders');
      expect(request.url.queryParameters, {'page': '1', 'page_size': '20'});
      expect(request.headers['authorization'], 'Bearer session-token');
      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Technician orders retrieved successfully.',
          'data': {
            'items': [
              {
                'id': 359,
                'order_number': 'TG-ORD-00359',
                'order_type': 'REFILL',
                'total_amount': 110,
                'currency': 'GHS',
                'payment_status': 'PAID',
                'order_status': 'COMPLETED',
                'delivery_status': 'ACCEPTED',
                'delivery_date': '2026-12-25',
                'delivery_slot_id': 7,
                'delivery_time_slot': '10:00 AM - 06:00 PM',
                'delivery_note':
                    'Accepted by distributor and assigned to technician',
                'item_summary': {
                  'item_name': 'Gas (10 L)',
                  'sku': 'PRD-U5VX6F-S10L',
                  'quantity': 2,
                  'item_count': 1,
                },
                'customer_notes': 'Call before arrival',
                'customer_name': 'John Doe',
                'customer_email': 'john@example.com',
                'customer_phone': '9876543210',
                'shipping_address': {
                  'address_line1': '15 Independence Ave',
                  'address_line2': 'Apt 4B',
                  'city': 'Accra',
                  'region': 'Greater Accra',
                  'state_region': 'Greater Accra',
                  'landmark': 'Near Clock Tower',
                  'postal_code': 'GA-100-0001',
                  'country': 'Ghana',
                },
                'distributor': {
                  'id': 34,
                  'business_name': 'Telegas Test Distributor',
                },
              },
            ],
            'total': 1,
            'page': 1,
            'page_size': 20,
            'total_pages': 1,
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    final api = TechnicianOrdersApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    final page = await api.getOrders(accessToken: 'session-token');
    final order = page.items.single;

    expect(page.total, 1);
    expect(page.page, 1);
    expect(page.pageSize, 20);
    expect(page.totalPages, 1);
    expect(order.id, 359);
    expect(order.orderNumber, 'TG-ORD-00359');
    expect(order.jobStatus, JobStatus.accepted);
    expect(order.itemSummary.itemName, 'Gas (10 L)');
    expect(order.itemSummary.quantity, 2);
    expect(order.customerEmail, 'john@example.com');
    expect(order.customerPhone, '9876543210');
    expect(
      order.shippingAddress?.formattedAddress,
      '15 Independence Ave, Apt 4B, Accra, Greater Accra, GA-100-0001, Ghana',
    );
    expect(order.distributorName, 'Telegas Test Distributor');
  });

  test('delivery status updates use the order id and blank note', () async {
    final statuses = <String>[];
    final client = MockClient((request) async {
      expect(request.method, 'PATCH');
      expect(
        request.url.path,
        '/api/v1/app/technician/orders/555/delivery-status',
      );
      expect(request.headers['authorization'], 'Bearer session-token');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      statuses.add(body['status'] as String);
      expect(body['note'], '');
      return http.Response(
        '{"status":true,"message":"Delivery status updated successfully."}',
        200,
      );
    });
    addTearDown(client.close);
    final api = TechnicianOrdersApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    await api.updateDeliveryStatus(
      orderId: 555,
      status: JobStatus.onTheWay,
      accessToken: 'session-token',
    );
    await api.updateDeliveryStatus(
      orderId: 555,
      status: JobStatus.completed,
      accessToken: 'session-token',
    );

    expect(statuses, ['ON_THE_WAY', 'COMPLETED']);
  });
}
