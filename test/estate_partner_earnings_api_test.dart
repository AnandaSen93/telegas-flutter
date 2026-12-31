import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/estate/earnings/estate_partner_earnings_api.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test('estate earnings fetch parses summary and settlement log', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(
        request.url.path,
        '/api/v1/app/estate-manager/earning-and-settlement-logs',
      );
      expect(request.headers['authorization'], 'Bearer session-token');
      return http.Response(
        jsonEncode({
          'status': true,
          'data': {
            'total_commission': 26.06,
            'total_settled': 10,
            'pending_settlement': 16.06,
            'logs': [
              {
                'log_type': 'SETTLEMENT',
                'id': 8,
                'amount': 10,
                'date_time': '2026-12-30T10:57:17',
                'total_earning': 26.06,
                'settlement_amount': 10,
                'settled_amount': 10,
                'pending_amount': 16.06,
                'settled_at': '2026-12-30T10:57:17',
              },
            ],
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    final api = EstatePartnerEarningsApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    final response = await api.getEarnings(accessToken: 'session-token');

    expect(response.totalCommission, 26.06);
    expect(response.totalSettled, 10);
    expect(response.pendingSettlement, 16.06);
    expect(response.logs.single.logType, 'SETTLEMENT');
  });
}
