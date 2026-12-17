import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class CustomerHomeApi {
  const CustomerHomeApi(this._client);

  final ApiClient _client;

  Future<CustomerHomeResponse> getHomepage({
    required String accessToken,
  }) async {
    final response = await _client.get(
      ApiEndpoints.customerHomepage,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load the customer homepage.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    return CustomerHomeResponse(
      purchased: _objectList(
        data['purchased'],
        'data.purchased',
      ).map(CustomerHomePackage.fromJson).toList(growable: false),
      notPurchased: _objectList(
        data['not_purchased'],
        'data.not_purchased',
      ).map(CustomerHomePackage.fromJson).toList(growable: false),
      latestOrder: data['latest_order'] == null
          ? null
          : CustomerHomeOrder.fromJson(
              _objectMap(data['latest_order'], 'data.latest_order'),
            ),
    );
  }

  Future<void> purchasePackage({
    required int packageId,
    required String accessToken,
    bool autoRenew = true,
    String customerNotes = '',
    String paymentMethod = 'DIRECT',
  }) async {
    final response = await _client.post(
      ApiEndpoints.customerSubscriptionPurchase,
      accessToken: accessToken,
      body: {
        'package_id': packageId,
        'auto_renew': autoRenew,
        'customer_notes': customerNotes,
        'payment_method': paymentMethod,
      },
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to purchase this package.',
      );
    }
  }

  Future<void> assignIotDevice({
    required String macAddress,
    required int subscriptionId,
    required String accessToken,
  }) async {
    final response = await _client.post(
      ApiEndpoints.customerIotDeviceAssign,
      accessToken: accessToken,
      body: {'mac_address': macAddress, 'subscription_id': subscriptionId},
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to assign this device.',
      );
    }
  }
}

class CustomerHomeResponse {
  const CustomerHomeResponse({
    required this.purchased,
    required this.notPurchased,
    required this.latestOrder,
  });

  final List<CustomerHomePackage> purchased;
  final List<CustomerHomePackage> notPurchased;
  final CustomerHomeOrder? latestOrder;
}

class CustomerHomeOrder {
  const CustomerHomeOrder({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.totalAmount,
    required this.currency,
    required this.paymentStatus,
    required this.orderStatus,
    required this.deliveryStatus,
    required this.deliveryNote,
    required this.itemSummary,
    required this.createdAt,
  });

  factory CustomerHomeOrder.fromJson(Map<String, Object?> json) {
    return CustomerHomeOrder(
      id: _requiredInt(json, 'id'),
      orderNumber: _requiredString(json, 'order_number'),
      orderType: _requiredString(json, 'order_type'),
      totalAmount: _requiredNum(json, 'total_amount'),
      currency: _requiredString(json, 'currency'),
      paymentStatus: _requiredString(json, 'payment_status'),
      orderStatus: _requiredString(json, 'order_status'),
      deliveryStatus: _requiredString(json, 'delivery_status'),
      deliveryNote: _nullableString(json, 'delivery_note'),
      itemSummary: CustomerHomeOrderItemSummary.fromJson(
        _objectMap(json['item_summary'], 'item_summary'),
      ),
      createdAt: _requiredString(json, 'created_at'),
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
  final String? deliveryNote;
  final CustomerHomeOrderItemSummary itemSummary;
  final String createdAt;

  String get formattedTotal =>
      '${currency == 'GHS' ? 'GH¢' : currency} ${totalAmount.toStringAsFixed(0)}';
}

class CustomerHomeOrderItemSummary {
  const CustomerHomeOrderItemSummary({
    required this.itemName,
    required this.sku,
    required this.quantity,
    required this.itemCount,
  });

  factory CustomerHomeOrderItemSummary.fromJson(Map<String, Object?> json) {
    return CustomerHomeOrderItemSummary(
      itemName: _requiredString(json, 'item_name'),
      sku: _requiredString(json, 'sku'),
      quantity: _requiredInt(json, 'quantity'),
      itemCount: _requiredInt(json, 'item_count'),
    );
  }

  final String itemName;
  final String sku;
  final int quantity;
  final int itemCount;
}

class CustomerHomePackage {
  const CustomerHomePackage({
    required this.packageId,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.billingCycle,
    required this.serviceType,
    required this.serviceName,
    required this.includedServices,
    this.subscriptionId,
    this.subscriptionStatus,
    this.daysRemaining,
    this.device,
  });

  factory CustomerHomePackage.fromJson(Map<String, Object?> json) {
    final deviceData = json['iot_device'];
    return CustomerHomePackage(
      packageId: _requiredInt(json, 'package_id'),
      name: _requiredString(json, 'name'),
      description: _requiredString(json, 'description'),
      price: _requiredNum(json, 'price'),
      currency: _requiredString(json, 'currency'),
      billingCycle: _requiredString(json, 'billing_cycle'),
      serviceType: _requiredString(json, 'service_type'),
      serviceName: _requiredString(json, 'service_name'),
      includedServices: _stringList(json['included_services']),
      subscriptionId: _optionalInt(json['subscription_id']),
      subscriptionStatus: _optionalString(json['status']),
      daysRemaining: _optionalInt(json['days_remaining']),
      device: deviceData == null
          ? null
          : CustomerHomeIotDevice.fromJson(
              _objectMap(deviceData, 'iot_device'),
            ),
    );
  }

  final int packageId;
  final String name;
  final String description;
  final num price;
  final String currency;
  final String billingCycle;
  final String serviceType;
  final String serviceName;
  final List<String> includedServices;
  final int? subscriptionId;
  final String? subscriptionStatus;
  final int? daysRemaining;
  final CustomerHomeIotDevice? device;

  String get selectionKey => (subscriptionId ?? packageId).toString();

  String get formattedPrice =>
      '${currency == 'GHS' ? 'GH¢' : currency} ${price.toStringAsFixed(0)}';
}

class CustomerHomeIotDevice {
  const CustomerHomeIotDevice({
    required this.id,
    required this.name,
    required this.address,
    required this.macAddress,
    required this.batteryVoltage,
    required this.batteryStatus,
    required this.signalQuality,
    required this.signalThreshold,
    required this.remainingPercentage,
    required this.currentLevel,
    required this.lastTelemetry,
  });

  factory CustomerHomeIotDevice.fromJson(Map<String, Object?> json) {
    final telemetry = _optionalObjectMap(json['telemetry']);
    final location = _optionalObjectMap(json['location']);
    final readingTime = telemetry?['reading_timestamp'] ?? json['last_sync_at'];
    return CustomerHomeIotDevice(
      id: _firstString(json['mopeka_device_id'], json['id']) ?? 'Unknown',
      name: _optionalString(json['name']) ?? 'Unnamed device',
      address: _optionalString(location?['address']) ?? 'Address unavailable',
      macAddress: _optionalString(json['mac_address']),
      batteryVoltage: _voltage(telemetry?['battery_voltage']),
      batteryStatus: _optionalString(telemetry?['battery_status']) ?? 'Unknown',
      signalQuality: _percentage(telemetry?['signal_quality_percent']),
      signalThreshold: _percentage(
        telemetry?['quality_threshold'],
        prefix: 'Threshold: ',
      ),
      remainingPercentage:
          _optionalNum(telemetry?['calculated_percentage'])?.toDouble() ?? 0,
      currentLevel: _centimeters(telemetry?['raw_level_cm']),
      lastTelemetry: _optionalString(readingTime) ?? 'Unavailable',
    );
  }

  final String id;
  final String name;
  final String address;
  final String? macAddress;
  final String batteryVoltage;
  final String batteryStatus;
  final String signalQuality;
  final String signalThreshold;
  final double remainingPercentage;
  final String currentLevel;
  final String lastTelemetry;
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be an object.');
  }
  return Map<String, Object?>.from(value);
}

Map<String, Object?>? _optionalObjectMap(Object? value) =>
    value == null ? null : _objectMap(value, 'nested data');

List<Map<String, Object?>> _objectList(Object? value, String field) {
  if (value is! List) {
    throw FormatException('Expected "$field" to be a list.');
  }
  return value.map((item) => _objectMap(item, field)).toList(growable: false);
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = _optionalString(json[key]);
  if (value == null || value.isEmpty) {
    throw FormatException('Expected "$key" to be a non-empty string.');
  }
  return value;
}

String? _optionalString(Object? value) => value is String
    ? value
    : value is num
    ? value.toString()
    : null;

String? _firstString(Object? first, Object? second) =>
    _optionalString(first) ?? _optionalString(second);

int _requiredInt(Map<String, Object?> json, String key) {
  final value = _optionalInt(json[key]);
  if (value == null) throw FormatException('Expected "$key" to be an integer.');
  return value;
}

int? _optionalInt(Object? value) => value is int
    ? value
    : value is num
    ? value.toInt()
    : null;

String? _nullableString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) {
    throw FormatException('Expected "$key" to be a string or null.');
  }
  return value;
}

num _requiredNum(Map<String, Object?> json, String key) {
  final value = _optionalNum(json[key]);
  if (value == null) throw FormatException('Expected "$key" to be numeric.');
  return value;
}

num? _optionalNum(Object? value) => value is num ? value : null;

List<String> _stringList(Object? value) {
  if (value is! List || value.any((item) => item is! String)) {
    throw const FormatException(
      'Expected "included_services" to be a list of strings.',
    );
  }
  return List<String>.unmodifiable(value.cast<String>());
}

String _voltage(Object? value) {
  final voltage = _optionalNum(value);
  return voltage == null ? 'N/A' : '${voltage.toStringAsFixed(2)} V';
}

String _percentage(Object? value, {String prefix = ''}) {
  final percentage = _optionalNum(value);
  if (percentage == null) return '${prefix}N/A';
  final number = percentage == percentage.roundToDouble()
      ? percentage.toInt().toString()
      : percentage.toStringAsFixed(1);
  return '$prefix$number%';
}

String _centimeters(Object? value) {
  final centimeters = _optionalNum(value);
  return centimeters == null ? 'N/A' : '${centimeters.toStringAsFixed(2)} cm';
}
