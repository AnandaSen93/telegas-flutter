import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class EstatePartnerEstatesApi {
  const EstatePartnerEstatesApi(this._client);

  final ApiClient _client;

  Future<void> addEstate({
    required String accessToken,
    required String estateName,
    required String estateCode,
    required String contactPerson,
    required String contactPhone,
    required String contactEmail,
    required String address,
    required String city,
    required String region,
    required String postalCode,
    required String country,
  }) async {
    final response = await _client.post(
      ApiEndpoints.estateManagerEstates,
      body: _estateBody(
        estateName: estateName,
        estateCode: estateCode,
        contactPerson: contactPerson,
        contactPhone: contactPhone,
        contactEmail: contactEmail,
        address: address,
        city: city,
        region: region,
        postalCode: postalCode,
        country: country,
      ),
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to add estate.',
      );
    }
  }

  Future<void> updateEstate({
    required String accessToken,
    required int estateId,
    required String estateName,
    required String estateCode,
    required String contactPerson,
    required String contactPhone,
    required String contactEmail,
    required String address,
    required String city,
    required String region,
    required String postalCode,
    required String country,
  }) async {
    final response = await _client.patch(
      ApiEndpoints.estateManagerEstateById(estateId),
      body: _estateBody(
        estateName: estateName,
        estateCode: estateCode,
        contactPerson: contactPerson,
        contactPhone: contactPhone,
        contactEmail: contactEmail,
        address: address,
        city: city,
        region: region,
        postalCode: postalCode,
        country: country,
      ),
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to update estate.',
      );
    }
  }

  Future<EstateManagerEstatesPage> getEstates({
    required String accessToken,
    required int page,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.estateManagerEstates,
      queryParameters: {
        'page': '$page',
        'page_size': '$pageSize',
        'sort_by': 'created_at',
        'sort_dir': 'desc',
      },
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load estates.',
      );
    }

    return EstateManagerEstatesPage.fromJson(
      _objectMap(response['data'], 'data'),
    );
  }
}

class EstateManagerEstatesPage {
  const EstateManagerEstatesPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory EstateManagerEstatesPage.fromJson(Map<String, Object?> json) {
    final items = _objectList(
      json['items'],
      'data.items',
    ).map(EstateManagerEstate.fromJson).toList(growable: false);
    final total = _requiredInt(json, 'total');
    final page = _requiredInt(json, 'page');
    final pageSize = _requiredInt(json, 'page_size');
    return EstateManagerEstatesPage(
      items: items,
      total: total,
      page: page,
      pageSize: pageSize,
      totalPages:
          _optionalInt(json, 'total_pages') ??
          (pageSize == 0 ? 1 : (total / pageSize).ceil()),
    );
  }

  final List<EstateManagerEstate> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
}

class EstateManagerEstate {
  const EstateManagerEstate({
    required this.id,
    required this.estateName,
    required this.estateCode,
    required this.contactPerson,
    required this.contactPhone,
    required this.contactEmail,
    required this.address,
    required this.city,
    required this.region,
    required this.postalCode,
    required this.country,
    required this.customerCount,
    required this.status,
  });

  factory EstateManagerEstate.fromJson(Map<String, Object?> json) =>
      EstateManagerEstate(
        id: _requiredInt(json, 'id'),
        estateName: _requiredString(json, 'estate_name'),
        estateCode: _optionalString(json, 'estate_code') ?? '',
        contactPerson: _optionalString(json, 'contact_person'),
        contactPhone: _optionalString(json, 'contact_phone') ?? '',
        contactEmail: _optionalString(json, 'contact_email') ?? '',
        address: _optionalString(json, 'address') ?? '',
        city: _optionalString(json, 'city') ?? '',
        region: _optionalString(json, 'region') ?? '',
        postalCode: _optionalString(json, 'postal_code') ?? '',
        country: _optionalString(json, 'country') ?? '',
        customerCount: _requiredInt(json, 'customer_count'),
        status: _requiredString(json, 'status'),
      );

  final int id;
  final String estateName;
  final String estateCode;
  final String? contactPerson;
  final String contactPhone;
  final String contactEmail;
  final String address;
  final String city;
  final String region;
  final String postalCode;
  final String country;
  final int customerCount;
  final String status;

  String get location => [
    address,
    city,
    region,
  ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');
}

Map<String, Object?> _estateBody({
  required String estateName,
  required String estateCode,
  required String contactPerson,
  required String contactPhone,
  required String contactEmail,
  required String address,
  required String city,
  required String region,
  required String postalCode,
  required String country,
}) => {
  'estate_name': estateName.trim(),
  'estate_code': estateCode.trim(),
  'contact_person': contactPerson.trim(),
  'contact_phone': contactPhone.trim(),
  'contact_email': contactEmail.trim(),
  'address': address.trim(),
  'city': city.trim(),
  'region': region.trim(),
  'postal_code': postalCode.trim(),
  'country': country.trim(),
};

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

List<Map<String, Object?>> _objectList(Object? value, String field) {
  if (value is! List || value.any((item) => item is! Map)) {
    throw FormatException('Expected "$field" to be a list of JSON objects.');
  }
  return value.map((item) => Map<String, Object?>.from(item as Map)).toList();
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
  if (value == null) return null;
  if (value is! String) {
    throw FormatException('Expected "$key" to be a string or null.');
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

int? _optionalInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! int) {
    throw FormatException('Expected "$key" to be an integer or null.');
  }
  return value;
}
