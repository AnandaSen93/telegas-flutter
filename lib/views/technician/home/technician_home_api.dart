import '../../../shared/models/job_status.dart';
import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class TechnicianHomeApi {
  const TechnicianHomeApi(this._client);

  final ApiClient _client;

  Future<TechnicianHomeData> getHomepage({required String accessToken}) async {
    final response = await _client.get(
      ApiEndpoints.technicianHomepage,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load the technician homepage.',
      );
    }

    return TechnicianHomeData.fromJson(_objectMap(response['data'], 'data'));
  }
}

class TechnicianHomeData {
  const TechnicianHomeData({
    required this.technicianId,
    required this.employeeCode,
    required this.distributorId,
    required this.assignedPendingOrderCount,
    required this.acceptedOrderCount,
    required this.completedOrderCount,
    required this.orders,
  });

  factory TechnicianHomeData.fromJson(Map<String, Object?> json) =>
      TechnicianHomeData(
        technicianId: _requiredInt(json, 'technician_id'),
        employeeCode: _requiredString(json, 'employee_code'),
        distributorId: _requiredInt(json, 'distributor_id'),
        assignedPendingOrderCount: _requiredInt(
          json,
          'assigned_pending_order_count',
        ),
        acceptedOrderCount: _requiredInt(json, 'accepted_order_count'),
        completedOrderCount: _requiredInt(json, 'completed_order_count'),
        orders: _requiredList(json, 'orders'),
      );

  final int technicianId;
  final String employeeCode;
  final int distributorId;
  final int assignedPendingOrderCount;
  final int acceptedOrderCount;
  final int completedOrderCount;
  final List<TechnicianHomeOrder> orders;

  TechnicianHomeData copyWith({List<TechnicianHomeOrder>? orders}) =>
      TechnicianHomeData(
        technicianId: technicianId,
        employeeCode: employeeCode,
        distributorId: distributorId,
        assignedPendingOrderCount: assignedPendingOrderCount,
        acceptedOrderCount: acceptedOrderCount,
        completedOrderCount: completedOrderCount,
        orders: orders ?? this.orders,
      );
}

class TechnicianHomeOrder {
  const TechnicianHomeOrder({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.status,
    required this.deliveryDate,
    required this.deliveryTimeSlot,
    required this.deliveryNote,
    required this.itemName,
    required this.customerName,
    required this.address,
    required this.customerNotes,
  });

  factory TechnicianHomeOrder.fromJson(Map<String, Object?> json) {
    final itemSummary = _objectMap(json['item_summary'], 'item_summary');
    final shippingAddress = json['shipping_address'] == null
        ? const <String, Object?>{}
        : _objectMap(json['shipping_address'], 'shipping_address');
    final deliveryStatus = _optionalString(json, 'delivery_status');
    final status = deliveryStatus?.trim().isNotEmpty == true
        ? deliveryStatus!
        : _requiredString(json, 'order_status');

    return TechnicianHomeOrder(
      id: _requiredInt(json, 'id'),
      orderNumber: _requiredString(json, 'order_number'),
      orderType: _requiredString(json, 'order_type'),
      status: _jobStatus(status),
      deliveryDate: _optionalString(json, 'delivery_date') ?? '',
      deliveryTimeSlot: _optionalString(json, 'delivery_time_slot') ?? '',
      deliveryNote: _optionalString(json, 'delivery_note') ?? '',
      itemName: _requiredString(itemSummary, 'item_name'),
      customerName: _requiredString(json, 'customer_name'),
      address: _address(shippingAddress),
      customerNotes: _optionalString(json, 'customer_notes') ?? '',
    );
  }

  final int id;
  final String orderNumber;
  final String orderType;
  final JobStatus status;
  final String deliveryDate;
  final String deliveryTimeSlot;
  final String deliveryNote;
  final String itemName;
  final String customerName;
  final String address;
  final String customerNotes;

  String get instructions => deliveryNote.isNotEmpty
      ? deliveryNote
      : customerNotes.isNotEmpty
      ? customerNotes
      : 'No delivery instructions';

  TechnicianHomeOrder copyWith({JobStatus? status}) => TechnicianHomeOrder(
    id: id,
    orderNumber: orderNumber,
    orderType: orderType,
    status: status ?? this.status,
    deliveryDate: deliveryDate,
    deliveryTimeSlot: deliveryTimeSlot,
    deliveryNote: deliveryNote,
    itemName: itemName,
    customerName: customerName,
    address: address,
    customerNotes: customerNotes,
  );
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

List<TechnicianHomeOrder> _requiredList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('Expected "$key" to be a JSON array.');
  }
  return value
      .map((item) => TechnicianHomeOrder.fromJson(_objectMap(item, key)))
      .toList();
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

String _address(Map<String, Object?> address) {
  final addressLine = _optionalString(address, 'address_line1')?.trim() ?? '';
  final city =
      _optionalString(address, 'city') ??
      _optionalString(address, 'state_region') ??
      _optionalString(address, 'region') ??
      '';
  return [addressLine, city].where((part) => part.isNotEmpty).join(', ');
}

JobStatus _jobStatus(String value) => switch (value.trim().toUpperCase()) {
  'ACCEPTED' => JobStatus.accepted,
  'ON_THE_WAY' || 'IN_TRANSIT' => JobStatus.onTheWay,
  'COMPLETED' || 'DELIVERED' => JobStatus.completed,
  _ => JobStatus.requested,
};
