import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/referral_affiliate/customers/referral_affiliate_customers_api.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test('affiliate customers add sends the API customer fields', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/app/affiliate/customers');
      expect(request.headers['authorization'], 'Bearer session-token');
      expect(jsonDecode(request.body), {
        'name': 'Kwame Mensah',
        'email': 'kwame.mensah@example.com',
        'phone': '+233241234567',
        'address_line1': '15 Liberation Rd',
        'city': 'Accra',
        'country': 'Ghana',
        'postal_code': '00233',
        'address_line2': 'Apt 4B',
        'date_of_birth': '1992-05-14',
        'gender': 'Male',
        'state': 'Greater Accra',
      });
      return http.Response(jsonEncode({'status': true}), 200);
    });
    addTearDown(client.close);
    final api = ReferralAffiliateCustomersApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    await api.addCustomer(
      accessToken: 'session-token',
      name: 'Kwame Mensah',
      email: 'kwame.mensah@example.com',
      phone: '+233241234567',
      addressLine1: '15 Liberation Rd',
      addressLine2: 'Apt 4B',
      city: 'Accra',
      country: 'Ghana',
      dateOfBirth: '1992-05-14',
      gender: 'Male',
      postalCode: '00233',
      state: 'Greater Accra',
    );
  });
  test(
    'affiliate customers fetch parses pagination and customer values',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/affiliate/customers');
        expect(request.url.queryParameters, {
          'page': '1',
          'page_size': '20',
          'sort_dir': 'desc',
        });
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'data': {
              'items': [
                {
                  'id': 1207,
                  'name': 'Test customer 3',
                  'email': 'test.cus.example@mail.com',
                  'phone': '5689789545',
                  'status': 'PENDING_VERIFICATION',
                  'created_at': '2026-12-30T06:56:32',
                  'alternate_phone': '+233241234568',
                  'date_of_birth': '1992-05-14',
                  'gender': 'Female',
                  'address_line1': '15 Liberation Rd',
                  'address_line2': 'Apt 4B',
                  'city': 'Accra',
                  'state': 'Greater Accra',
                  'postal_code': '00233',
                  'country': 'Ghana',
                  'referral': {
                    'affiliate_code': 'AFF-RHQ5UB',
                    'referral_status': 'ATTRIBUTED',
                  },
                },
              ],
              'total': 4,
              'page': 1,
              'page_size': 20,
              'total_pages': 1,
            },
          }),
          200,
        );
      });
      addTearDown(client.close);
      final api = ReferralAffiliateCustomersApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final page = await api.getCustomers(
        accessToken: 'session-token',
        page: 1,
        pageSize: 20,
      );

      expect(page.total, 4);
      expect(page.page, 1);
      expect(page.totalPages, 1);
      expect(page.items.single.name, 'Test customer 3');
      expect(page.items.single.email, 'test.cus.example@mail.com');
      expect(page.items.single.alternatePhone, '+233241234568');
      expect(page.items.single.dateOfBirth, DateTime(1992, 5, 14));
      expect(page.items.single.gender, 'Female');
      expect(page.items.single.addressLine1, '15 Liberation Rd');
      expect(page.items.single.addressLine2, 'Apt 4B');
      expect(page.items.single.city, 'Accra');
      expect(page.items.single.state, 'Greater Accra');
      expect(page.items.single.postalCode, '00233');
      expect(page.items.single.country, 'Ghana');
    },
  );

  test('affiliate customer detail parses default addresses array', () async {
    final item = AffiliateCustomerItem.fromJson({
      'id': 1190,
      'name': 'Test customer 2',
      'email': 'test.cus.2@mail.com',
      'phone': '0980987896',
      'status': 'ACTIVE',
      'addresses': [
        {
          'address_line1': 'tetst',
          'address_line2': null,
          'city': 'test',
          'state_region': 'Greater Accra',
          'postal_code': '90887',
          'country': 'Ghana',
          'is_default': true,
        },
      ],
    });

    expect(item.addressLine1, 'tetst');
    expect(item.city, 'test');
    expect(item.state, 'Greater Accra');
    expect(item.postalCode, '90887');
    expect(item.country, 'Ghana');
  });
}
