import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegas/shared/network/api_client.dart';
import 'package:telegas/shared/network/app_api.dart';
import 'package:telegas/shared/network/auth_session_provider.dart';
import 'package:telegas/shared/network/login_response.dart';
import 'package:telegas/views/customer/profile/customer_profile_provider.dart';

void main() {
  test('uploads a selected profile image with multipart form data', () async {
    final client = MockClient((request) async {
      expect(request.method, 'PATCH');
      expect(request.url.path, '/api/v1/app/profile');
      expect(
        request.headers['content-type'],
        startsWith('multipart/form-data; boundary='),
      );
      expect(request.body, contains('name'));
      expect(request.body, contains('avatar.jpg'));
      expect(request.body, contains('avatar-bytes'));
      return http.Response('{"status":true,"message":"Profile updated."}', 200);
    });
    final api = AppApi(
      ApiClient(client: client, baseUri: Uri.parse('https://api.example.com')),
    );

    await api.updateProfile(
      accessToken: 'session-token',
      body: {'name': 'Profile User'},
      avatarBytes: Uint8List.fromList('avatar-bytes'.codeUnits),
      avatarFileName: 'avatar.jpg',
    );

    client.close();
  });

  test(
    'loads and saves profile fields using the authenticated profile API',
    () async {
      final client = MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer session-token');
        if (request.method == 'GET') {
          expect(request.url.path, '/api/v1/app/profile');
          return http.Response(
            jsonEncode({
              'status': true,
              'data': {
                'name': 'Profile User',
                'email': 'profile@example.com',
                'phone': '+233200000000',
                'gender': 'Female',
                'date_of_birth': '1992-04-15',
              },
            }),
            200,
          );
        }

        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/app/profile');
        expect(jsonDecode(request.body), {
          'name': 'Updated Profile User',
          'phone': '+233201111111',
          'gender': 'Male',
          'date_of_birth': '1990-08-21',
        });
        return http.Response(
          '{"status":true,"message":"Profile updated."}',
          200,
        );
      });
      final api = AppApi(
        ApiClient(
          client: client,
          baseUri: Uri.parse('https://api.example.com'),
        ),
      );
      final session = AuthSessionProvider()
        ..save(
          const LoginData(
            accessToken: 'session-token',
            tokenType: 'bearer',
            user: LoginUser(
              id: 21,
              name: 'Login User',
              email: 'login@example.com',
              phone: '+233200000001',
              userType: 'CUSTOMER',
              status: 'ACTIVE',
            ),
            affiliateProfile: null,
          ),
        );
      final profile = CustomerProfileProvider();
      profile.hydrateFromSession(session);

      await profile.loadProfile(api, session);

      expect(profile.name, 'Profile User');
      expect(profile.email, 'profile@example.com');
      expect(profile.mobileNumber, '+233200000000');
      expect(profile.gender, 'Female');
      expect(profile.dateOfBirth, DateTime(1992, 4, 15));

      profile
        ..setName('Updated Profile User')
        ..setMobileNumber('+233201111111')
        ..setGender('Male')
        ..setDateOfBirth(DateTime(1990, 8, 21));
      await profile.saveProfile(api, session);

      expect(session.user?.name, 'Updated Profile User');
      expect(session.user?.phone, '+233201111111');
      client.close();
    },
  );
}
