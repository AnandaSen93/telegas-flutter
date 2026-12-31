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
  });

  factory AffiliateCustomerItem.fromJson(Map<String, Object?> json) {
    final referral = json['referral'];
    final referralMap = referral is Map
        ? Map<String, Object?>.from(referral)
        : const <String, Object?>{};
    return AffiliateCustomerItem(
      id: _requiredInt(json, 'id'),
      name: _requiredString(json, 'name'),
      email: _requiredString(json, 'email'),
      phone: _requiredString(json, 'phone'),
      status: _requiredString(json, 'status'),
      createdAt: _requiredString(json, 'created_at'),
      referralStatus: _optionalString(referralMap, 'referral_status') ?? '',
    );
  }

  final int id;
  final String name;
  final String email;
  final String phone;
  final String status;
  final String createdAt;
  final String referralStatus;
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
