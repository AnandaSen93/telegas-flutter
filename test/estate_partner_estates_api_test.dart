import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_estates_api.dart';
import 'package:telegas/views/partner/estate/units/estate_partner_units_provider.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test('add estate sends all form values in the request body', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/app/estate-manager/estates');
      expect(request.headers['authorization'], 'Bearer session-token');
      expect(jsonDecode(request.body), {
        'estate_name': 'Sunset Heights',
        'estate_code': 'EST-1050',
        'contact_person': 'Kwame Mensah',
        'contact_phone': '',
        'contact_email': '',
        'address': '12 Cantonments Road',
        'city': 'Accra',
        'region': 'Greater Accra',
        'postal_code': '',
        'country': 'Ghana',
      });
      return http.Response(
        '{"status":true,"message":"Estate added successfully."}',
        201,
      );
    });
    addTearDown(client.close);
    final api = EstatePartnerEstatesApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    await api.addEstate(
      accessToken: 'session-token',
      estateName: ' Sunset Heights ',
      estateCode: ' EST-1050 ',
      contactPerson: ' Kwame Mensah ',
      contactPhone: '',
      contactEmail: '',
      address: ' 12 Cantonments Road ',
      city: ' Accra ',
      region: ' Greater Accra ',
      postalCode: '',
      country: ' Ghana ',
    );
  });

  test(
    'update estate patches the matching estate and all form values',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/app/estate-manager/estates/52');
        expect(request.headers['authorization'], 'Bearer session-token');
        expect(jsonDecode(request.body), {
          'estate_name': 'Sunset Heights',
          'estate_code': 'EST-1050',
          'contact_person': 'Kwame Mensah',
          'contact_phone': '+233260464528',
          'contact_email': 'estate@example.com',
          'address': '12 Cantonments Road',
          'city': 'Accra',
          'region': 'Greater Accra',
          'postal_code': 'GA-001',
          'country': 'Ghana',
        });
        return http.Response(
          '{"status":true,"message":"Estate updated successfully."}',
          200,
        );
      });
      addTearDown(client.close);
      final api = EstatePartnerEstatesApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      await api.updateEstate(
        accessToken: 'session-token',
        estateId: 52,
        estateName: ' Sunset Heights ',
        estateCode: ' EST-1050 ',
        contactPerson: ' Kwame Mensah ',
        contactPhone: ' +233260464528 ',
        contactEmail: ' estate@example.com ',
        address: ' 12 Cantonments Road ',
        city: ' Accra ',
        region: ' Greater Accra ',
        postalCode: ' GA-001 ',
        country: ' Ghana ',
      );
    },
  );

  test(
    'estate list request sends pagination, sort and auth parameters',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/app/estate-manager/estates');
        expect(request.url.queryParameters, {
          'page': '2',
          'page_size': '20',
          'sort_by': 'created_at',
          'sort_dir': 'desc',
        });
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(jsonEncode(_responsePage(2)), 200);
      });
      addTearDown(client.close);
      final api = EstatePartnerEstatesApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );

      final result = await api.getEstates(
        accessToken: 'session-token',
        page: 2,
      );

      expect(result.items.single.estateName, 'Estate page 2');
      expect(result.items.single.contactPerson, 'Kwame Mensah');
      expect(
        result.items.single.location,
        '12 Cantonments Road, Accra, Greater Accra',
      );
      expect(result.total, 21);
      expect(result.page, 2);
      expect(result.pageSize, 20);
      expect(result.totalPages, 2);
    },
  );

  test(
    'estate provider replaces its items when loading another page',
    () async {
      final client = MockClient((request) async {
        final page = int.parse(request.url.queryParameters['page']!);
        return http.Response(jsonEncode(_responsePage(page)), 200);
      });
      addTearDown(client.close);
      final api = EstatePartnerEstatesApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );
      final provider = EstatePartnerUnitsProvider();
      addTearDown(provider.dispose);

      await provider.loadPage(api, accessToken: 'session-token', page: 1);

      expect(provider.units.single.unitNumber, 'Estate page 1');
      expect(provider.page, 1);
      expect(provider.total, 21);
      expect(provider.canGoToPreviousPage, isFalse);
      expect(provider.canGoToNextPage, isTrue);

      await provider.loadPage(api, accessToken: 'session-token', page: 2);

      expect(provider.units.single.unitNumber, 'Estate page 2');
      expect(provider.page, 2);
      expect(provider.canGoToPreviousPage, isTrue);
      expect(provider.canGoToNextPage, isFalse);
    },
  );
}

Map<String, Object?> _responsePage(int page) => {
  'status': true,
  'message': 'Estates retrieved successfully.',
  'data': {
    'items': [
      {
        'id': page,
        'estate_name': 'Estate page $page',
        'estate_code': 'EST-$page',
        'contact_person': 'Kwame Mensah',
        'address': '12 Cantonments Road',
        'city': 'Accra',
        'region': 'Greater Accra',
        'customer_count': 1,
        'status': 'ACTIVE',
      },
    ],
    'total': 21,
    'page': page,
    'page_size': 20,
    'total_pages': 2,
  },
};
