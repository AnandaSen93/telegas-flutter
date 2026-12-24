import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class CustomerServicesApi {
  const CustomerServicesApi(this._client);

  final ApiClient _client;

  Future<CustomerRefillResponse> getActiveRefills({
    required String? accessToken,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }

    final response = await _client.get(
      ApiEndpoints.customerRefill,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load your active refill packages.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    final items = _objectList(
      data['items'],
      'data.items',
    ).map(CustomerRefillSubscription.fromJson).toList(growable: false);
    return CustomerRefillResponse(
      hasActiveSubscription: _requiredBool(data, 'has_active_subscription'),
      activeCount: _requiredInt(data, 'active_count'),
      items: items,
    );
  }

  Future<CustomerDeliveryTimeslotsResponse> getDeliveryTimeslots({
    required DateTime date,
    required String? accessToken,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }

    final response = await _client.get(
      ApiEndpoints.customerDeliveryTimeslots,
      queryParameters: {'date': _apiDate(date)},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load delivery timeslots.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    final slots = _objectList(
      data['slots'],
      'data.slots',
    ).map(CustomerDeliveryTimeslot.fromJson).toList(growable: false);
    return CustomerDeliveryTimeslotsResponse(
      date: _requiredString(data, 'date'),
      day: _requiredString(data, 'day'),
      dayEnabled: _requiredBool(data, 'day_enabled'),
      slots: slots,
    );
  }

  Future<void> createRefillOrder({
    required String? accessToken,
    required String customerNotes,
    required DateTime deliveryDate,
    required int deliverySlotId,
    required int productId,
    required int quantity,
    required int variationId,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }

    final response = await _client.post(
      ApiEndpoints.customerRefillOrder,
      accessToken: accessToken,
      body: {
        'customer_notes': customerNotes,
        'delivery_date': _apiDate(deliveryDate),
        'delivery_slot_id': deliverySlotId,
        'payment_method': 'DIRECT',
        'product_id': productId,
        'quantity': quantity,
        'variation_id': variationId,
      },
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to submit your refill order.',
      );
    }
  }

  Future<void> updateDeliveryAddress({
    required String? accessToken,
    required String addressLine1,
    required String addressLine2,
    required String city,
    required String country,
    required String landmark,
    required String postalCode,
    required String stateRegion,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }

    final response = await _client.put(
      ApiEndpoints.customerAddress,
      accessToken: accessToken,
      body: {
        'address_line1': addressLine1,
        'address_line2': addressLine2,
        'city': city,
        'country': country,
        'landmark': landmark,
        'postal_code': postalCode,
        'state_region': stateRegion,
      },
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to update your delivery address.',
      );
    }
  }
}

String _apiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

class CustomerDeliveryTimeslotsResponse {
  const CustomerDeliveryTimeslotsResponse({
    required this.date,
    required this.day,
    required this.dayEnabled,
    required this.slots,
  });

  final String date;
  final String day;
  final bool dayEnabled;
  final List<CustomerDeliveryTimeslot> slots;
}

class CustomerDeliveryTimeslot {
  const CustomerDeliveryTimeslot({
    required this.id,
    required this.label,
    required this.status,
  });

  factory CustomerDeliveryTimeslot.fromJson(Map<String, Object?> json) {
    return CustomerDeliveryTimeslot(
      id: _requiredInt(json, 'id'),
      label: _requiredString(json, 'label'),
      status: _requiredBool(json, 'status'),
    );
  }

  final int id;
  final String label;
  final bool status;
}

class CustomerRefillResponse {
  const CustomerRefillResponse({
    required this.hasActiveSubscription,
    required this.activeCount,
    required this.items,
  });

  final bool hasActiveSubscription;
  final int activeCount;
  final List<CustomerRefillSubscription> items;
}

class CustomerRefillSubscription {
  const CustomerRefillSubscription({
    required this.subscriptionId,
    required this.packageId,
    required this.status,
    required this.package,
    required this.product,
  });

  factory CustomerRefillSubscription.fromJson(Map<String, Object?> json) {
    return CustomerRefillSubscription(
      subscriptionId: _requiredInt(json, 'subscription_id'),
      packageId: _requiredInt(json, 'package_id'),
      status: _requiredString(json, 'status'),
      package: CustomerRefillPackage.fromJson(
        _objectMap(json['package'], 'package'),
      ),
      product: CustomerRefillProduct.fromJson(
        _objectMap(json['product'], 'product'),
      ),
    );
  }

  final int subscriptionId;
  final int packageId;
  final String status;
  final CustomerRefillPackage package;
  final CustomerRefillProduct product;
}

class CustomerRefillPackage {
  const CustomerRefillPackage({
    required this.name,
    required this.description,
    required this.serviceType,
  });

  factory CustomerRefillPackage.fromJson(Map<String, Object?> json) {
    return CustomerRefillPackage(
      name: _requiredString(json, 'name'),
      description: _requiredString(json, 'description'),
      serviceType: _requiredString(json, 'service_type'),
    );
  }

  final String name;
  final String description;
  final String serviceType;
}

class CustomerRefillProduct {
  const CustomerRefillProduct({
    required this.id,
    required this.unitPrice,
    required this.currency,
    required this.variations,
  });

  factory CustomerRefillProduct.fromJson(Map<String, Object?> json) {
    return CustomerRefillProduct(
      id: _requiredInt(json, 'id'),
      unitPrice: _requiredNum(json, 'unit_price'),
      currency: _requiredString(json, 'currency'),
      variations: _objectList(
        json['variations'],
        'product.variations',
      ).map(CustomerProductVariant.fromJson).toList(growable: false),
    );
  }

  final int id;
  final num unitPrice;
  final String currency;
  final List<CustomerProductVariant> variations;
}

class CustomerProductVariant {
  const CustomerProductVariant({
    required this.id,
    required this.label,
    required this.effectivePrice,
  });

  factory CustomerProductVariant.fromJson(Map<String, Object?> json) {
    return CustomerProductVariant(
      id: _requiredInt(json, 'id'),
      label: _requiredString(json, 'label'),
      effectivePrice: _requiredNum(json, 'effective_price'),
    );
  }

  final int id;
  final String label;
  final num effectivePrice;
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be an object.');
  }
  return Map<String, Object?>.from(value);
}

List<Map<String, Object?>> _objectList(Object? value, String field) {
  if (value is! List) {
    throw FormatException('Expected "$field" to be a list.');
  }
  return value.map((item) => _objectMap(item, field)).toList(growable: false);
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
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('Expected "$key" to be an integer.');
}

num _requiredNum(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is num) return value;
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('Expected "$key" to be numeric.');
}

bool _requiredBool(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! bool) {
    throw FormatException('Expected "$key" to be a boolean.');
  }
  return value;
}
