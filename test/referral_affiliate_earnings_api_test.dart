import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/referral_affiliate/earnings/referral_affiliate_earnings_api.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test('affiliate earnings fetch parses summary and earning logs', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(
        request.url.path,
        '/api/v1/app/affiliate/earning-and-settlement-logs',
      );
      expect(request.headers['authorization'], 'Bearer session-token');
      return http.Response(
        jsonEncode({
          'status': true,
          'data': {
            'total_commission': 52.7,
            'total_settled': 0,
            'pending_settlement': 52.7,
            'logs': [
              {
                'log_type': 'EARNING',
                'id': 33,
                'amount': 5.8,
                'date_time': '2026-12-30T10:34:30',
                'order_id': 503,
                'customer_id': 1242,
                'customer_name': 'Sample Aff Customer',
                'product_type': 'PRODUCT',
                'product_id': 58,
                'item_name': 'Gas',
                'quantity': 2,
                'purchase_amount': 116,
                'commission_percent_snapshot': 5,
                'total_earning': 5.8,
                'earned_at': '2026-12-30T10:34:30',
              },
            ],
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    final api = ReferralAffiliateEarningsApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    final response = await api.getEarnings(accessToken: 'session-token');

    expect(response.totalCommission, 52.7);
    expect(response.totalSettled, 0);
    expect(response.pendingSettlement, 52.7);
    expect(response.logs.single.customerName, 'Sample Aff Customer');
    expect(response.logs.single.amount, 5.8);
  });
}
