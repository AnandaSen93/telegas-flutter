import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class EstatePartnerCustomersApi {
  const EstatePartnerCustomersApi(this._client);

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
    String? alternatePhone,
    DateTime? dateOfBirth,
    String? gender,
    String? addressLine2,
    String? stateRegion,
    int? estateId,
    String? unitNumber,
  }) async {
    final response = await _client.post(
      ApiEndpoints.estateManagerCustomers,
      body: _customerBody(
        name: name,
        email: email,
        phone: phone,
        alternatePhone: alternatePhone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        status: 'ACTIVE',
        addressType: 'RESIDENTIAL',
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        stateRegion: stateRegion,
        postalCode: postalCode,
        country: country,
        estateId: estateId,
        unitNumber: unitNumber,
      ),
      accessToken: accessToken,
    );
    _ensureSuccess(response, 'Unable to add customer.');
  }

  Future<void> updateCustomer({
    required String accessToken,
    required int customerId,
    required String name,
    required String email,
    required String phone,
    required String status,
    required String addressType,
    required String addressLine1,
    required String city,
    required String postalCode,
    required String country,
    String? alternatePhone,
    DateTime? dateOfBirth,
    String? gender,
    String? addressLine2,
    String? landmark,
    String? stateRegion,
    int? estateId,
    String? unitNumber,
    String? blockName,
    String? floor,
    String? meterNumber,
    String? referralCode,
  }) async {
    final response = await _client.put(
      ApiEndpoints.estateManagerCustomerById(customerId),
      body: _customerBody(
        name: name,
        email: email,
        phone: phone,
        alternatePhone: alternatePhone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        status: status,
        addressType: addressType,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        landmark: landmark,
        city: city,
        stateRegion: stateRegion,
        postalCode: postalCode,
        country: country,
        estateId: estateId,
        unitNumber: unitNumber,
        blockName: blockName,
        floor: floor,
        meterNumber: meterNumber,
        referralCode: referralCode,
      ),
      accessToken: accessToken,
    );
    _ensureSuccess(response, 'Unable to update customer.');
  }

  Future<EstatePartnerCustomersPage> getCustomers({
    required String accessToken,
    required int estateId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.estateManagerCustomers,
      queryParameters: {
        'estate_id': '$estateId',
        'page': '$page',
        'page_size': '$pageSize',
      },
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load estate customers.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    final items = _items(data).map(EstatePartnerCustomer.fromJson).toList();
    final currentPage = _optionalInt(data['page']) ?? page;
    final currentPageSize = _optionalInt(data['page_size']) ?? pageSize;
    final total = _optionalInt(data['total']) ?? items.length;
    return EstatePartnerCustomersPage(
      items: items,
      total: total,
      page: currentPage,
      pageSize: currentPageSize,
      totalPages:
          _optionalInt(data['total_pages']) ??
          (currentPageSize == 0 ? 1 : (total / currentPageSize).ceil()),
    );
  }
}

Map<String, Object?> _customerBody({
  required String name,
  required String email,
  required String phone,
  required String status,
  required String addressType,
  required String addressLine1,
  required String city,
  required String postalCode,
  required String country,
  String? alternatePhone,
  DateTime? dateOfBirth,
  String? gender,
  String? addressLine2,
  String? landmark,
  String? stateRegion,
  int? estateId,
  String? unitNumber,
  String? blockName,
  String? floor,
  String? meterNumber,
  String? referralCode,
}) => {
  'name': name.trim(),
  'email': email.trim(),
  'phone': phone.trim(),
  'alternate_phone': _nullableText(alternatePhone),
  'date_of_birth': dateOfBirth == null ? null : _dateString(dateOfBirth),
  'gender': _nullableText(gender),
  'status': status,
  'address_type': addressType,
  'address_line1': addressLine1.trim(),
  'address_line2': _nullableText(addressLine2),
  'landmark': _nullableText(landmark),
  'city': city.trim(),
  'state_region': _nullableText(stateRegion),
  'postal_code': postalCode.trim(),
  'country': country.trim(),
  'referral_code': _nullableText(referralCode),
  'estate_id': estateId,
  'unit_number': _nullableText(unitNumber),
  'block_name': _nullableText(blockName),
  'floor': _nullableText(floor),
  'meter_number': _nullableText(meterNumber),
};

void _ensureSuccess(Map<String, Object?> response, String fallbackMessage) {
  if (response['status'] == true) return;
  final message = response['message'];
  throw ApiException(
    message: message is String && message.trim().isNotEmpty
        ? message
        : fallbackMessage,
  );
}

String? _nullableText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

String _dateString(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

class EstatePartnerCustomersPage {
  const EstatePartnerCustomersPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  final List<EstatePartnerCustomer> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
}

class EstatePartnerCustomer {
  const EstatePartnerCustomer({
    required this.name,
    this.id,
    this.email,
    this.phone,
    this.status,
    this.alternatePhone,
    this.dateOfBirth,
    this.gender,
    this.addressType,
    this.addressLine1,
    this.addressLine2,
    this.landmark,
    this.city,
    this.stateRegion,
    this.postalCode,
    this.country,
    this.estateId,
    this.unitNumber,
    this.blockName,
    this.floor,
    this.meterNumber,
    this.referralCode,
  });

  factory EstatePartnerCustomer.fromJson(Map<String, Object?> json) {
    final user = json['user'] is Map
        ? _objectMap(json['user'], 'user')
        : const <String, Object?>{};
    final address = json['address'] is Map
        ? _objectMap(json['address'], 'address')
        : const <String, Object?>{};
    final firstName = _firstString(json, user, const ['first_name']);
    final lastName = _firstString(json, user, const ['last_name']);
    final name =
        _firstString(json, user, const [
          'customer_name',
          'customer_full_name',
          'full_name',
          'display_name',
          'name',
        ]) ??
        [
          firstName,
          lastName,
        ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
    if (name.trim().isEmpty) {
      throw const FormatException(
        'Expected an estate customer name in the API response.',
      );
    }

    final rawId = json['id'] ?? json['customer_id'] ?? user['id'];
    return EstatePartnerCustomer(
      id: _optionalId(rawId),
      name: name,
      email: _firstString(json, user, const [
        'customer_email',
        'email',
        'email_address',
      ]),
      phone: _firstString(json, user, const [
        'customer_phone',
        'phone',
        'phone_number',
        'contact_phone',
      ]),
      status: _firstString(json, user, const ['status', 'account_status']),
      alternatePhone: _firstString(json, user, const ['alternate_phone']),
      dateOfBirth: _firstString(json, user, const ['date_of_birth']),
      gender: _firstString(json, user, const ['gender']),
      addressType: _firstString(json, address, const ['address_type']),
      addressLine1: _firstString(json, address, const ['address_line1']),
      addressLine2: _firstString(json, address, const ['address_line2']),
      landmark: _firstString(json, address, const ['landmark']),
      city: _firstString(json, address, const ['city']),
      stateRegion: _firstString(json, address, const [
        'state_region',
        'region',
      ]),
      postalCode: _firstString(json, address, const ['postal_code']),
      country: _firstString(json, address, const ['country']),
      estateId: _optionalId(json['estate_id']),
      unitNumber: _firstString(json, const {}, const ['unit_number']),
      blockName: _firstString(json, const {}, const ['block_name']),
      floor: _firstString(json, const {}, const ['floor']),
      meterNumber: _firstString(json, const {}, const ['meter_number']),
      referralCode: _firstString(json, const {}, const ['referral_code']),
    );
  }

  final int? id;
  final String name;
  final String? email;
  final String? phone;
  final String? status;
  final String? alternatePhone;
  final String? dateOfBirth;
  final String? gender;
  final String? addressType;
  final String? addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? country;
  final int? estateId;
  final String? unitNumber;
  final String? blockName;
  final String? floor;
  final String? meterNumber;
  final String? referralCode;
}

List<Map<String, Object?>> _items(Map<String, Object?> data) {
  final rawItems = data['items'] ?? data['customers'];
  if (rawItems is! List) {
    throw const FormatException(
      'Expected "data.items" to be a list of estate customers.',
    );
  }
  return rawItems.map((item) => _objectMap(item, 'data.items')).toList();
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

String? _firstString(
  Map<String, Object?> json,
  Map<String, Object?> nested,
  List<String> keys,
) {
  for (final key in keys) {
    final value = json[key] ?? nested[key];
    if (value is String && value.trim().isNotEmpty) return value;
  }
  return null;
}

int? _optionalId(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw const FormatException(
    'Expected customer and estate IDs to be integers.',
  );
}

int? _optionalInt(Object? value) {
  if (value == null) return null;
  if (value is! int) {
    throw const FormatException('Expected an integer pagination value.');
  }
  return value;
}
