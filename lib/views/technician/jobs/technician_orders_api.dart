import '../../../shared/models/job_status.dart';
import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class TechnicianOrdersApi {
  const TechnicianOrdersApi(this._client);

  final ApiClient _client;

  Future<TechnicianOrdersPage> getOrders({
    required String accessToken,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.technicianOrders,
      queryParameters: {'page': '$page', 'page_size': '$pageSize'},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load technician orders.',
      );
    }
    return TechnicianOrdersPage.fromJson(_objectMap(response['data'], 'data'));
  }

  Future<void> updateDeliveryStatus({
    required int orderId,
    required JobStatus status,
    required String accessToken,
  }) async {
    final apiStatus = switch (status) {
      JobStatus.accepted => 'ACCEPTED',
      JobStatus.onTheWay => 'ON_THE_WAY',
      JobStatus.completed => 'COMPLETED',
      JobStatus.requested => throw ArgumentError.value(status, 'status'),
    };
    final response = await _client.patch(
      ApiEndpoints.technicianOrderDeliveryStatus(orderId),
      body: {'status': apiStatus, 'note': ''},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to update technician delivery status.',
      );
    }
  }
}

class TechnicianOrdersPage {
  const TechnicianOrdersPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory TechnicianOrdersPage.fromJson(Map<String, Object?> json) =>
      TechnicianOrdersPage(
        items: _requiredList(
          json,
          'items',
        ).map(TechnicianOrder.fromJson).toList(),
        total: _requiredInt(json, 'total'),
        page: _requiredInt(json, 'page'),
        pageSize: _requiredInt(json, 'page_size'),
        totalPages: _requiredInt(json, 'total_pages'),
      );

  final List<TechnicianOrder> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
}

class TechnicianOrder {
  const TechnicianOrder({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.totalAmount,
    required this.currency,
    required this.paymentStatus,
    required this.orderStatus,
    required this.deliveryStatus,
    required this.itemSummary,
    required this.customerName,
    required this.shippingAddress,
    required this.distributorName,
    this.deliveryDate,
    this.deliveryTimeSlot,
    this.deliveryNote,
    this.customerEmail,
    this.customerPhone,
    this.customerNotes,
    this.createdAt,
    this.completedAt,
  });

  factory TechnicianOrder.fromJson(Map<String, Object?> json) {
    final shippingAddress = json['shipping_address'] == null
        ? null
        : TechnicianOrderAddress.fromJson(
            _objectMap(json['shipping_address'], 'shipping_address'),
          );
    final distributor = json['distributor'] == null
        ? const <String, Object?>{}
        : _objectMap(json['distributor'], 'distributor');

    return TechnicianOrder(
      id: _requiredInt(json, 'id'),
      orderNumber: _requiredString(json, 'order_number'),
      orderType: _requiredString(json, 'order_type'),
      totalAmount: _requiredNum(json, 'total_amount'),
      currency: _requiredString(json, 'currency'),
      paymentStatus: _requiredString(json, 'payment_status'),
      orderStatus: _requiredString(json, 'order_status'),
      deliveryStatus: _optionalString(json, 'delivery_status') ?? '',
      itemSummary: TechnicianOrderItemSummary.fromJson(
        _objectMap(json['item_summary'], 'item_summary'),
      ),
      customerName: _requiredString(json, 'customer_name'),
      shippingAddress: shippingAddress,
      distributorName: _optionalString(distributor, 'business_name'),
      deliveryDate: _optionalString(json, 'delivery_date'),
      deliveryTimeSlot: _optionalString(json, 'delivery_time_slot'),
      deliveryNote: _optionalString(json, 'delivery_note'),
      customerEmail: _optionalString(json, 'customer_email'),
      customerPhone: _optionalString(json, 'customer_phone'),
      customerNotes: _optionalString(json, 'customer_notes'),
      createdAt: _optionalString(json, 'created_at'),
      completedAt: _optionalString(json, 'completed_at'),
    );
  }

  final int id;
  final String orderNumber;
  final String orderType;
  final num totalAmount;
  final String currency;
  final String paymentStatus;
  final String orderStatus;
  final String deliveryStatus;
  final TechnicianOrderItemSummary itemSummary;
  final String customerName;
  final TechnicianOrderAddress? shippingAddress;
  final String? distributorName;
  final String? deliveryDate;
  final String? deliveryTimeSlot;
  final String? deliveryNote;
  final String? customerEmail;
  final String? customerPhone;
  final String? customerNotes;
  final String? createdAt;
  final String? completedAt;

  JobStatus get jobStatus =>
      switch ((deliveryStatus.isNotEmpty ? deliveryStatus : orderStatus)
          .trim()
          .toUpperCase()) {
        'ACCEPTED' => JobStatus.accepted,
        'ON_THE_WAY' || 'IN_TRANSIT' => JobStatus.onTheWay,
        'COMPLETED' || 'DELIVERED' => JobStatus.completed,
        _ => JobStatus.requested,
      };
}

class TechnicianOrderItemSummary {
  const TechnicianOrderItemSummary({
    required this.itemName,
    required this.quantity,
    this.sku,
  });

  factory TechnicianOrderItemSummary.fromJson(Map<String, Object?> json) =>
      TechnicianOrderItemSummary(
        itemName: _requiredString(json, 'item_name'),
        quantity: _requiredInt(json, 'quantity'),
        sku: _optionalString(json, 'sku'),
      );

  final String itemName;
  final int quantity;
  final String? sku;
}

class TechnicianOrderAddress {
  const TechnicianOrderAddress({
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.region,
    this.landmark,
    this.postalCode,
    this.country,
  });

  factory TechnicianOrderAddress.fromJson(Map<String, Object?> json) =>
      TechnicianOrderAddress(
        addressLine1: _optionalString(json, 'address_line1'),
        addressLine2: _optionalString(json, 'address_line2'),
        city: _optionalString(json, 'city'),
        region:
            _optionalString(json, 'state_region') ??
            _optionalString(json, 'region'),
        landmark: _optionalString(json, 'landmark'),
        postalCode: _optionalString(json, 'postal_code'),
        country: _optionalString(json, 'country'),
      );

  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? region;
  final String? landmark;
  final String? postalCode;
  final String? country;

  String get formattedAddress =>
      [addressLine1, addressLine2, city, region, postalCode, country]
          .whereType<String>()
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .join(', ');
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

List<Map<String, Object?>> _requiredList(
  Map<String, Object?> json,
  String key,
) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('Expected "$key" to be a JSON array.');
  }
  return value.map((item) => _objectMap(item, key)).toList();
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

num _requiredNum(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! num) {
    throw FormatException('Expected "$key" to be a number.');
  }
  return value;
}
