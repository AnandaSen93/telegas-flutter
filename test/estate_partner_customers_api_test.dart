import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/estate/customers/estate_partner_customers_api.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test(
    'add customer posts authenticated customer and estate details',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/app/estate-manager/customers');
        expect(request.headers['authorization'], 'Bearer session-token');
        final body = jsonDecode(request.body) as Map<String, Object?>;
        expect(body, {
          'name': 'Ama Mensah',
          'email': 'ama@example.com',
          'phone': '+233260001122',
          'alternate_phone': '+233240001122',
          'date_of_birth': '1990-04-12',
          'gender': 'Female',
          'status': 'ACTIVE',
          'address_type': 'RESIDENTIAL',
          'address_line1': '12 Cantonments Road',
          'address_line2': 'Flat 4',
          'landmark': null,
          'city': 'Accra',
          'state_region': 'Greater Accra',
          'postal_code': 'GA-001',
          'country': 'Ghana',
          'referral_code': null,
          'estate_id': 52,
          'unit_number': 'Unit 4',
          'block_name': null,
          'floor': null,
          'meter_number': null,
        });
        expect(body, isNot(contains('password')));
        return http.Response(
          '{"status":true,"message":"Customer added successfully."}',
          201,
        );
      });
      addTearDown(client.close);
      final api = EstatePartnerCustomersApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await api.addCustomer(
        accessToken: 'session-token',
        name: ' Ama Mensah ',
        email: ' ama@example.com ',
        phone: ' +233260001122 ',
        alternatePhone: ' +233240001122 ',
        dateOfBirth: DateTime(1990, 4, 12),
        gender: 'Female',
        addressLine1: ' 12 Cantonments Road ',
        addressLine2: ' Flat 4 ',
        city: ' Accra ',
        stateRegion: ' Greater Accra ',
        postalCode: ' GA-001 ',
        country: ' Ghana ',
        estateId: 52,
        unitNumber: ' Unit 4 ',
      );
    },
  );

  test('update customer sends the full PUT payload with bearer auth', () async {
    final client = MockClient((request) async {
      expect(request.method, 'PUT');
      expect(request.url.path, '/api/v1/app/estate-manager/customers/1199');
      expect(request.headers['authorization'], 'Bearer session-token');
      final body = jsonDecode(request.body) as Map<String, Object?>;
      expect(body, {
        'name': 'Ama Mensah',
        'email': 'ama@example.com',
        'phone': '+233260001122',
        'alternate_phone': '+233240001122',
        'date_of_birth': '1990-04-12',
        'gender': 'Female',
        'status': 'PENDING_VERIFICATION',
        'address_type': 'BILLING',
        'address_line1': '12 Cantonments Road',
        'address_line2': 'Flat 4',
        'landmark': 'Near Clock Tower',
        'city': 'Accra',
        'state_region': 'Greater Accra',
        'postal_code': 'GA-001',
        'country': 'Ghana',
        'referral_code': 'REF-A',
        'estate_id': 52,
        'unit_number': 'Unit 4',
        'block_name': 'Block A',
        'floor': '2',
        'meter_number': 'M-901',
      });
      expect(body, isNot(contains('password')));
      return http.Response(
        '{"status":true,"message":"Customer updated successfully."}',
        200,
      );
    });
    addTearDown(client.close);
    final api = EstatePartnerCustomersApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    await api.updateCustomer(
      accessToken: 'session-token',
      customerId: 1199,
      name: ' Ama Mensah ',
      email: ' ama@example.com ',
      phone: ' +233260001122 ',
      alternatePhone: ' +233240001122 ',
      dateOfBirth: DateTime(1990, 4, 12),
      gender: 'Female',
      status: 'PENDING_VERIFICATION',
      addressType: 'BILLING',
      addressLine1: ' 12 Cantonments Road ',
      addressLine2: ' Flat 4 ',
      landmark: ' Near Clock Tower ',
      city: ' Accra ',
      stateRegion: ' Greater Accra ',
      postalCode: ' GA-001 ',
      country: ' Ghana ',
      estateId: 52,
      unitNumber: ' Unit 4 ',
      blockName: ' Block A ',
      floor: ' 2 ',
      meterNumber: ' M-901 ',
      referralCode: ' REF-A ',
    );
  });

  test(
    'customer list request includes estate, paging and bearer token',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/estate-manager/customers');
        expect(request.url.queryParameters, {
          'estate_id': '52',
          'page': '1',
          'page_size': '20',
        });
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'status': true,
            'message': 'Estate customers retrieved successfully.',
            'data': {
              'items': [
                {
                  'id': 18,
                  'customer_name': 'Ama Mensah',
                  'customer_email': 'ama@example.com',
                  'customer_phone': '+233260001122',
                  'status': 'ACTIVE',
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
      final api = EstatePartnerCustomersApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final result = await api.getCustomers(
        accessToken: 'session-token',
        estateId: 52,
      );

      expect(result.items.single.name, 'Ama Mensah');
      expect(result.items.single.email, 'ama@example.com');
      expect(result.items.single.phone, '+233260001122');
      expect(result.items.single.status, 'ACTIVE');
      expect(result.total, 1);
      expect(result.totalPages, 1);
    },
  );

  test('customer name can be composed from nested user details', () {
    final customer = EstatePartnerCustomer.fromJson({
      'customer_id': 19,
      'user': {
        'first_name': 'Kwame',
        'last_name': 'Mensah',
        'email': 'kwame@example.com',
      },
    });

    expect(customer.name, 'Kwame Mensah');
    expect(customer.id, 19);
    expect(customer.email, 'kwame@example.com');
  });
}
