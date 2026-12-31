import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class EstatePartnerHomeApi {
  const EstatePartnerHomeApi(this._client);

  final ApiClient _client;

  Future<EstateManagerHomepage> getHomepage({
    required String accessToken,
  }) async {
    final response = await _client.get(
      ApiEndpoints.estateManagerHomepage,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load the estate manager homepage.',
      );
    }

    return EstateManagerHomepage.fromJson(_objectMap(response['data'], 'data'));
  }
}

class EstateManagerHomepage {
  const EstateManagerHomepage({
    required this.estateManagerId,
    required this.totalEstateCount,
    required this.totalCustomerCount,
    required this.totalIotDeviceCount,
    required this.latestEstate,
  });

  factory EstateManagerHomepage.fromJson(Map<String, Object?> json) =>
      EstateManagerHomepage(
        estateManagerId: _requiredInt(json, 'estate_manager_id'),
        totalEstateCount: _requiredInt(json, 'total_estate_count'),
        totalCustomerCount: _requiredInt(json, 'total_customer_count'),
        totalIotDeviceCount: _requiredInt(json, 'total_iot_device_count'),
        latestEstate: json['latest_estate'] == null
            ? null
            : EstateManagerLatestEstate.fromJson(
                _objectMap(json['latest_estate'], 'latest_estate'),
              ),
      );

  final int estateManagerId;
  final int totalEstateCount;
  final int totalCustomerCount;
  final int totalIotDeviceCount;
  final EstateManagerLatestEstate? latestEstate;
}

class EstateManagerLatestEstate {
  const EstateManagerLatestEstate({
    required this.id,
    required this.estateName,
    required this.estateCode,
    required this.city,
    required this.region,
  });

  factory EstateManagerLatestEstate.fromJson(Map<String, Object?> json) =>
      EstateManagerLatestEstate(
        id: _requiredInt(json, 'id'),
        estateName: _requiredString(json, 'estate_name'),
        estateCode: _requiredString(json, 'estate_code'),
        city: _optionalString(json, 'city') ?? '',
        region: _optionalString(json, 'region') ?? '',
      );

  final int id;
  final String estateName;
  final String estateCode;
  final String city;
  final String region;

  String get location => region.trim().isNotEmpty ? region : city;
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
