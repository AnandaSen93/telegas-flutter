import 'dart:typed_data';

import '../../../shared/network/api_endpoints.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';

class ProfileApi {
  const ProfileApi(this._client);

  final ApiClient _client;

  Future<ProfileResponse> getProfile({required String accessToken}) async {
    final json = await _client.get(
      ApiEndpoints.profile,
      accessToken: accessToken,
    );
    if (json['status'] == false) {
      final message = json['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to fetch your profile.',
      );
    }
    return ProfileResponse.fromJson(json);
  }

  // Sends profile fields and an optional avatar with multipart PATCH.
  Future<JsonMap> updateProfile({
    required String accessToken,
    required String name,
    required String phone,
    String? alternatePhone,
    String? gender,
    String? dateOfBirth,
    bool includeAddress = true,
    String? addressType,
    String? addressLine1,
    String? addressLine2,
    String? landmark,
    String? city,
    String? stateRegion,
    String? postalCode,
    String? country,
    bool removeAvatar = false,
    Uint8List? avatarBytes,
    String? avatarFileName,
  }) async {
    final fields = <String, Object?>{
      'name': name,
      'phone': phone,
      'alternate_phone': alternatePhone,
      'gender': gender,
      'date_of_birth': dateOfBirth,
      'remove_avatar': removeAvatar,
      if (includeAddress) ...{
        'address_type': addressType,
        'address_line1': addressLine1,
        'address_line2': addressLine2,
        'landmark': landmark,
        'city': city,
        'state_region': stateRegion,
        'postal_code': postalCode,
        'country': country,
      },
    };
    final json = await _client.patchMultipart(
      ApiEndpoints.profile,
      body: fields,
      accessToken: accessToken,
      avatarBytes: avatarBytes,
      avatarFileName: avatarFileName,
    );
    if (json['status'] == false) {
      final message = json['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to update your profile.',
      );
    }
    return json;
  }
}

class ProfileResponse {
  const ProfileResponse({required this.message, required this.data});

  final String message;
  final ProfileData data;

  factory ProfileResponse.fromJson(JsonMap json) {
    final dataValue = json['data'];
    if (dataValue is! Map) {
      throw const FormatException(
        'The profile response did not contain a data object.',
      );
    }
    return ProfileResponse(
      message: json['message'] is String ? json['message'] as String : '',
      data: ProfileData.fromJson(Map<String, Object?>.from(dataValue)),
    );
  }
}

class ProfileData {
  const ProfileData({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.alternatePhone,
    required this.dateOfBirth,
    required this.gender,
    required this.userType,
    required this.status,
    required this.avatar,
    required this.avatarUrl,
    required this.addresses,
    required this.raw,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String? alternatePhone;
  final String? dateOfBirth;
  final String? gender;
  final String userType;
  final String status;
  final String? avatar;
  final String? avatarUrl;
  final List<ProfileAddress> addresses;
  final JsonMap raw;

  factory ProfileData.fromJson(JsonMap json) {
    final addressesValue = json['addresses'];
    final addresses = <ProfileAddress>[];
    if (addressesValue is List) {
      for (final value in addressesValue) {
        if (value is Map) {
          addresses.add(
            ProfileAddress.fromJson(Map<String, Object?>.from(value)),
          );
        }
      }
    }
    final avatar = json['avatar'] is String ? json['avatar'] as String : null;
    final avatarUrl = json['avatar_url'] is String
        ? json['avatar_url'] as String
        : avatar;
    return ProfileData(
      id: json['id'] is int ? json['id'] as int : 0,
      name: json['name'] is String ? json['name'] as String : '',
      email: json['email'] is String ? json['email'] as String : '',
      phone: json['phone'] is String ? json['phone'] as String : '',
      alternatePhone: json['alternate_phone'] is String
          ? json['alternate_phone'] as String
          : null,
      dateOfBirth: json['date_of_birth'] is String
          ? json['date_of_birth'] as String
          : null,
      gender: json['gender'] is String ? json['gender'] as String : null,
      userType: json['user_type'] is String ? json['user_type'] as String : '',
      status: json['status'] is String ? json['status'] as String : '',
      avatar: avatar,
      avatarUrl: avatarUrl,
      addresses: addresses,
      raw: json,
    );
  }
}

class ProfileAddress {
  const ProfileAddress({
    required this.addressLine1,
    required this.addressLine2,
    required this.addressType,
    required this.landmark,
    required this.city,
    required this.stateRegion,
    required this.postalCode,
    required this.country,
    required this.isDefault,
  });

  final String addressLine1;
  final String? addressLine2;
  final String? addressType;
  final String? landmark;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? country;
  final bool isDefault;

  factory ProfileAddress.fromJson(JsonMap json) => ProfileAddress(
    addressLine1: json['address_line1'] is String
        ? json['address_line1'] as String
        : '',
    addressLine2: json['address_line2'] is String
        ? json['address_line2'] as String
        : null,
    addressType: json['address_type'] is String
        ? json['address_type'] as String
        : null,
    landmark: json['landmark'] is String ? json['landmark'] as String : null,
    city: json['city'] is String ? json['city'] as String : null,
    stateRegion: json['state_region'] is String
        ? json['state_region'] as String
        : null,
    postalCode: json['postal_code'] is String
        ? json['postal_code'] as String
        : null,
    country: json['country'] is String ? json['country'] as String : null,
    isDefault: json['is_default'] == true,
  );
}
