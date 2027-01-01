import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class ReferralAffiliateCustomersApi {
  const ReferralAffiliateCustomersApi(this._client);

  final ApiClient _client;

  Future<void> addCustomer({
    required String accessToken,
    required String name,
    required String email,
    required String phone,
    required String addressLine1,
    required String city,
    required String postalCode,
    required String country,
    String? addressLine2,
    String? dateOfBirth,
    String? gender,
    String? state,
  }) async {
    final body = <String, Object?>{
      'name': name,
      'email': email,
      'phone': phone,
      'address_line1': addressLine1,
      'city': city,
      'country': country,
      'postal_code': postalCode,
    };
    if (addressLine2 != null) body['address_line2'] = addressLine2;
    if (dateOfBirth != null) body['date_of_birth'] = dateOfBirth;
    if (gender != null) body['gender'] = gender;
    if (state != null) body['state'] = state;
    final response = await _client.post(
      ApiEndpoints.affiliateCustomers,
      accessToken: accessToken,
      body: body,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to add customer.',
      );
    }
  }

  Future<ReferralAffiliateCustomerPage> getCustomers({
    required String accessToken,
    required int page,
    required int pageSize,
  }) async {
    final response = await _client.get(
      ApiEndpoints.affiliateCustomers,
      accessToken: accessToken,
      queryParameters: {
        'page': '$page',
        'page_size': '$pageSize',
        'sort_dir': 'desc',
      },
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load affiliate customers.',
      );
    }

    return ReferralAffiliateCustomerPage.fromJson(
      _objectMap(response['data'], 'data'),
    );
  }

  Future<AffiliateCustomerItem> getCustomer({
    required String accessToken,
    required int customerId,
  }) async {
    final response = await _client.get(
      ApiEndpoints.customerById(customerId),
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load customer details.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    final customer = data['customer'] is Map
        ? Map<String, Object?>.from(data['customer'] as Map)
        : data;
    return AffiliateCustomerItem.fromJson({...data, ...customer});
  }
}

class ReferralAffiliateCustomerPage {
  const ReferralAffiliateCustomerPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory ReferralAffiliateCustomerPage.fromJson(Map<String, Object?> json) {
    final items = json['items'];
    if (items is! List) {
      throw const FormatException('Expected "items" to be a JSON array.');
    }
    return ReferralAffiliateCustomerPage(
      items: items
          .map(
            (item) => AffiliateCustomerItem.fromJson(
              _objectMap(item, 'customer item'),
            ),
          )
          .toList(growable: false),
      total: _requiredInt(json, 'total'),
      page: _requiredInt(json, 'page'),
      pageSize: _requiredInt(json, 'page_size'),
      totalPages: _requiredInt(json, 'total_pages'),
    );
  }

  final List<AffiliateCustomerItem> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
}

class AffiliateCustomerItem {
  const AffiliateCustomerItem({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.createdAt,
    required this.referralStatus,
    this.alternatePhone,
    this.dateOfBirth,
    this.gender,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.country,
  });

  factory AffiliateCustomerItem.fromJson(Map<String, Object?> json) {
    final customer = json['customer'] is Map
        ? Map<String, Object?>.from(json['customer'] as Map)
        : json;
    final address = customer['address'] is Map
        ? Map<String, Object?>.from(customer['address'] as Map)
        : customer['shipping_address'] is Map
        ? Map<String, Object?>.from(customer['shipping_address'] as Map)
        : customer['addresses'] is List
        ? _defaultAddress(customer['addresses'] as List)
        : const <String, Object?>{};
    final referral = json['referral'];
    final referralMap = referral is Map
        ? Map<String, Object?>.from(referral)
        : const <String, Object?>{};
    final dateOfBirth = _optionalString(customer, 'date_of_birth');
    return AffiliateCustomerItem(
      id: _requiredInt(customer, 'id'),
      name: _requiredString(customer, 'name'),
      email: _requiredString(customer, 'email'),
      phone: _requiredString(customer, 'phone'),
      status: _requiredString(customer, 'status'),
      createdAt: _optionalString(customer, 'created_at') ?? '',
      referralStatus: _optionalString(referralMap, 'referral_status') ?? '',
      alternatePhone: _optionalString(customer, 'alternate_phone'),
      dateOfBirth: dateOfBirth == null || dateOfBirth.isEmpty
          ? null
          : DateTime.tryParse(dateOfBirth),
      gender: _optionalString(customer, 'gender'),
      addressLine1:
          _optionalString(customer, 'address_line1') ??
          _optionalString(address, 'address_line1'),
      addressLine2:
          _optionalString(customer, 'address_line2') ??
          _optionalString(address, 'address_line2'),
      city:
          _optionalString(customer, 'city') ?? _optionalString(address, 'city'),
      state:
          _optionalString(customer, 'state') ??
          _optionalString(address, 'state') ??
          _optionalString(address, 'state_region'),
      postalCode:
          _optionalString(customer, 'postal_code') ??
          _optionalString(customer, 'pincode') ??
          _optionalString(address, 'postal_code'),
      country:
          _optionalString(customer, 'country') ??
          _optionalString(address, 'country'),
    );
  }

  final int id;
  final String name;
  final String email;
  final String phone;
  final String status;
  final String createdAt;
  final String referralStatus;
  final String? alternatePhone;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
}

Map<String, Object?> _defaultAddress(List<Object?> addresses) {
  for (final value in addresses) {
    if (value is! Map) continue;
    final address = Map<String, Object?>.from(value);
    if (address['is_default'] == true) return address;
  }
  for (final value in addresses) {
    if (value is Map) return Map<String, Object?>.from(value);
  }
  return const <String, Object?>{};
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Expected "$key" to be a non-empty string.');
  }
  return value;
}

String? _optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  return value is String ? value : null;
}

int _requiredInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('Expected "$key" to be an integer.');
  }
  return value;
}
