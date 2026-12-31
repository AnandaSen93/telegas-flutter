import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class ReferralAffiliateHomeApi {
  const ReferralAffiliateHomeApi(this._client);

  final ApiClient _client;

  Future<ReferralAffiliateHomepage> getHomepage({
    required String accessToken,
  }) async {
    final response = await _client.get(
      ApiEndpoints.affiliateHomepage,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load the affiliate homepage.',
      );
    }

    return ReferralAffiliateHomepage.fromJson(
      _objectMap(response['data'], 'data'),
    );
  }
}

class ReferralAffiliateHomepage {
  const ReferralAffiliateHomepage({
    required this.affiliateUserId,
    required this.referralCode,
    required this.totalEarningAmount,
    required this.totalReferralCustomerCount,
    required this.recentReferralCustomers,
  });

  factory ReferralAffiliateHomepage.fromJson(Map<String, Object?> json) {
    final customers = json['recent_referral_customers'];
    if (customers is! List) {
      throw const FormatException(
        'Expected "recent_referral_customers" to be a JSON array.',
      );
    }

    return ReferralAffiliateHomepage(
      affiliateUserId: _requiredInt(json, 'affiliate_user_id'),
      referralCode: _requiredString(json, 'referral_code'),
      totalEarningAmount: _requiredDouble(json, 'total_earning_amount'),
      totalReferralCustomerCount: _requiredInt(
        json,
        'total_referral_customer_count',
      ),
      recentReferralCustomers: customers
          .map(
            (customer) => ReferralAffiliateCustomer.fromJson(
              _objectMap(customer, 'recent_referral_customers item'),
            ),
          )
          .toList(growable: false),
    );
  }

  final int affiliateUserId;
  final String referralCode;
  final double totalEarningAmount;
  final int totalReferralCustomerCount;
  final List<ReferralAffiliateCustomer> recentReferralCustomers;
}

class ReferralAffiliateCustomer {
  const ReferralAffiliateCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.createdAt,
    required this.totalEarning,
  });

  factory ReferralAffiliateCustomer.fromJson(Map<String, Object?> json) =>
      ReferralAffiliateCustomer(
        id: _requiredInt(json, 'id'),
        name: _requiredString(json, 'name'),
        email: _requiredString(json, 'email'),
        phone: _requiredString(json, 'phone'),
        status: _requiredString(json, 'status'),
        createdAt: _requiredString(json, 'created_at'),
        totalEarning: _requiredDouble(json, 'total_earning'),
      );

  final int id;
  final String name;
  final String email;
  final String phone;
  final String status;
  final String createdAt;
  final double totalEarning;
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

int _requiredInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('Expected "$key" to be an integer.');
  }
  return value;
}

double _requiredDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value.toDouble();
  if (value is double) return value;
  throw FormatException('Expected "$key" to be a number.');
}
