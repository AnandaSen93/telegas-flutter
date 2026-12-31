import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/views/partner/estate/home/estate_partner_home_api.dart';
import 'package:telegas/views/shared/api/api_client.dart';

void main() {
  test('estate manager homepage fetch parses dashboard data', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/app/estate-manager/homepage');
      expect(request.headers['authorization'], 'Bearer session-token');
      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Estate manager homepage retrieved successfully.',
          'data': {
            'estate_manager_id': 485,
            'total_estate_count': 3,
            'total_customer_count': 1,
            'total_iot_device_count': 0,
            'latest_estate': {
              'id': 52,
              'estate_name': 'Sunset Heights',
              'estate_code': 'EST-1050',
              'city': 'Accra',
              'region': 'Greater Accra',
            },
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    final api = EstatePartnerHomeApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    final homepage = await api.getHomepage(accessToken: 'session-token');

    expect(homepage.estateManagerId, 485);
    expect(homepage.totalEstateCount, 3);
    expect(homepage.totalCustomerCount, 1);
    expect(homepage.totalIotDeviceCount, 0);
    expect(homepage.latestEstate?.estateName, 'Sunset Heights');
    expect(homepage.latestEstate?.estateCode, 'EST-1050');
    expect(homepage.latestEstate?.location, 'Greater Accra');
  });

  test('estate manager homepage accepts no latest estate', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'status': true,
          'data': {
            'estate_manager_id': 485,
            'total_estate_count': 0,
            'total_customer_count': 0,
            'total_iot_device_count': 0,
            'latest_estate': null,
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    final api = EstatePartnerHomeApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    final homepage = await api.getHomepage(accessToken: 'session-token');

    expect(homepage.latestEstate, isNull);
    expect(homepage.totalEstateCount, 0);
  });
}
