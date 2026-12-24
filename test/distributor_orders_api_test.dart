import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/views/distributor/orders/distributor_orders_api.dart';

void main() {
  group('DistributorOrdersPage.fromJson', () {
    test('parses the updated nested orders response and assignment status', () {
      final page = DistributorOrdersPage.fromJson({
        'items': [
          {
            'status': 'PENDING',
            'orders': {
              'id': 390,
              'order_number': 'TG-ORD-00390',
              'order_type': 'REFILL',
              'total_amount': 20,
              'currency': 'GHS',
              'order_status': 'COMPLETED',
              'delivery_status': 'REQUESTED',
              'customer_name': 'Test User',
              'customer_notes': 'Call before arrival',
              'subtotal': 20,
              'discount_amount': 0,
              'tax_amount': 0,
              'delivery_fee': 0,
              'item_summary': {'item_name': 'Water (10 L)', 'quantity': 2},
              'items': [
                {
                  'item_name': 'Water (10 L)',
                  'sku': 'PRD-WATER-10L',
                  'quantity': 2,
                  'unit_price': 10,
                  'total_price': 20,
                },
              ],
              'shipping_address': {
                'address_line1': '15 Independence Ave',
                'landmark': 'Near Clock Tower',
                'city': 'Accra',
              },
            },
            'technician': null,
          },
          {
            'status': 'ACCEPTED',
            'orders': {'id': 391, 'order_number': 'TG-ORD-00391'},
            'technician': {'name': 'Assigned Technician'},
          },
          {
            'status': 'COMPLETED',
            'orders': {'id': 392, 'order_number': 'TG-ORD-00392'},
            'technician': null,
          },
        ],
        'total': 3,
        'page': 1,
        'page_size': 20,
        'total_pages': 1,
      });

      final pending = page.items[0];
      expect(page.total, 3);
      expect(pending.id, 390);
      expect(pending.statusLabel, 'Requested');
      expect(pending.canAssign, isTrue);
      expect(pending.isCompleted, isFalse);
      expect(pending.customerNotes, 'Call before arrival');
      expect(pending.subtotal, 20);
      expect(pending.items.single.sku, 'PRD-WATER-10L');
      expect(pending.landmark, 'Near Clock Tower');
      expect(pending.formattedAddress, '15 Independence Ave, Accra');
      expect(page.items[1].statusLabel, 'Accepted');
      expect(page.items[1].canAssign, isFalse);
      expect(page.items[2].isCompleted, isTrue);
    });

    test('continues to parse the previous order log response shape', () {
      final page = DistributorOrdersPage.fromJson({
        'items': [
          {
            'log_id': 17,
            'log_status': 'PENDING',
            'logged_at': '2026-12-24T06:35:57',
            'order': {'id': 390, 'order_number': 'TG-ORD-00390'},
          },
        ],
        'total': 1,
        'page': 1,
        'page_size': 20,
      });

      expect(page.items.single.logId, 17);
      expect(page.items.single.loggedAt, '2026-12-24T06:35:57');
      expect(page.items.single.canAssign, isTrue);
    });
  });
}
