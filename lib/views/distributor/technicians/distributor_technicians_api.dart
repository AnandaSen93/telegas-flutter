import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class DistributorTechniciansApi {
  const DistributorTechniciansApi(this._client);

  final ApiClient _client;

  Future<void> addTechnician({
    required String accessToken,
    required String email,
    required String name,
    required String phone,
  }) async {
    final response = await _client.post(
      ApiEndpoints.distributorTechnicians,
      body: {'email': email, 'name': name, 'phone': phone},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to add distributor technician.',
      );
    }
  }

  Future<DistributorTechniciansPage> getTechnicians({
    required String accessToken,
    required int page,
    int pageSize = 50,
  }) async {
    final response = await _client.get(
      ApiEndpoints.distributorTechnicians,
      queryParameters: {'page': '$page', 'page_size': '$pageSize'},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load distributor technicians.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    return DistributorTechniciansPage.fromJson(data);
  }
}

class DistributorTechniciansPage {
  const DistributorTechniciansPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory DistributorTechniciansPage.fromJson(Map<String, Object?> json) {
    final items = _objectList(
      json['items'],
      'data.items',
    ).map(DistributorTechnician.fromJson).toList(growable: false);
    final total = _requiredInt(json, 'total');
    final page = _requiredInt(json, 'page');
    final pageSize = _requiredInt(json, 'page_size');
    return DistributorTechniciansPage(
      items: items,
      total: total,
      page: page,
      pageSize: pageSize,
      totalPages:
          _optionalInt(json, 'total_pages') ??
          (pageSize == 0 ? 1 : (total / pageSize).ceil()),
    );
  }

  final List<DistributorTechnician> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
}

class DistributorTechnician {
  const DistributorTechnician({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.employeeCode,
    required this.vehicleType,
    required this.vehicleRegistrationNumber,
    required this.availabilityStatus,
    required this.status,
    required this.activeJobs,
    required this.completedJobs,
    required this.overdueJobs,
    required this.currentWorkload,
  });

  factory DistributorTechnician.fromJson(Map<String, Object?> json) {
    return DistributorTechnician(
      id: _requiredInt(json, 'id'),
      name: _requiredString(json, 'name'),
      email: _optionalString(json, 'email'),
      phone: _optionalString(json, 'phone'),
      employeeCode: _optionalString(json, 'employee_code'),
      vehicleType: _optionalString(json, 'vehicle_type'),
      vehicleRegistrationNumber: _optionalString(
        json,
        'vehicle_registration_no',
      ),
      availabilityStatus: _optionalString(json, 'availability_status'),
      status: _optionalString(json, 'status'),
      activeJobs: _optionalInt(json, 'active_jobs') ?? 0,
      completedJobs: _optionalInt(json, 'completed_jobs') ?? 0,
      overdueJobs: _optionalInt(json, 'overdue_jobs') ?? 0,
      currentWorkload: _optionalInt(json, 'current_workload') ?? 0,
    );
  }

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? employeeCode;
  final String? vehicleType;
  final String? vehicleRegistrationNumber;
  final String? availabilityStatus;
  final String? status;
  final int activeJobs;
  final int completedJobs;
  final int overdueJobs;
  final int currentWorkload;
}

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
