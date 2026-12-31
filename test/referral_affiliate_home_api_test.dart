import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/referral_affiliate/home/referral_affiliate_home_api.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test('affiliate homepage fetch parses dashboard data', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/app/affiliate/homepage');
      expect(request.headers['authorization'], 'Bearer session-token');
      return http.Response(
        jsonEncode({
          'status': true,
          'data': {
            'affiliate_user_id': 484,
            'referral_code': 'AFF-RHQ5UB',
            'total_earning_amount': 23.45,
            'total_referral_customer_count': 4,
            'recent_referral_customers': [
              {
                'id': 1207,
                'name': 'Test customer 3',
                'email': 'test.cus.example@mail.com',
                'phone': '5689789545',
                'status': 'PENDING_VERIFICATION',
                'avatar_url': null,
                'gender': null,
                'created_at': '2026-12-30T06:56:32',
                'total_earning': 0,
              },
            ],
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    final api = ReferralAffiliateHomeApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    final homepage = await api.getHomepage(accessToken: 'session-token');

    expect(homepage.affiliateUserId, 484);
    expect(homepage.referralCode, 'AFF-RHQ5UB');
    expect(homepage.totalEarningAmount, 23.45);
    expect(homepage.totalReferralCustomerCount, 4);
    expect(
      homepage.recentReferralCustomers.single.status,
      'PENDING_VERIFICATION',
    );
  });
}
