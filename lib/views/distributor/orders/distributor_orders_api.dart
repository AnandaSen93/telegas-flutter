import 'package:flutter/material.dart';

import '../../../shared/models/job_status.dart';
import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class DistributorOrdersApi {
  const DistributorOrdersApi(this._client);

  final ApiClient _client;

  Future<DistributorOrdersPage> getOrders({
    required String accessToken,
    required int page,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.distributorOrders,
      queryParameters: {'page': '$page', 'page_size': '$pageSize'},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load distributor orders.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    return DistributorOrdersPage.fromJson(data);
  }

  Future<void> acceptOrder({
    required String accessToken,
    required int orderId,
    required int technicianId,
  }) async {
    final response = await _client.post(
      ApiEndpoints.distributorOrderAccept(orderId),
      body: {'technician_id': technicianId},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to assign the technician to this order.',
      );
    }
  }

  Future<void> rejectOrder({
    required String accessToken,
    required int orderId,
  }) async {
    final response = await _client.post(
      ApiEndpoints.distributorOrderReject(orderId),
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to reject this order.',
      );
    }
  }
}

class DistributorOrdersPage {
  const DistributorOrdersPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory DistributorOrdersPage.fromJson(Map<String, Object?> json) {
    final items = _objectList(
      json['items'],
      'data.items',
    ).map(DistributorOrder.fromLogJson).toList(growable: false);
    final page = _requiredInt(json, 'page');
    final pageSize = _requiredInt(json, 'page_size');
    final total = _requiredInt(json, 'total');
    return DistributorOrdersPage(
      items: items,
      total: total,
      page: page,
      pageSize: pageSize,
      totalPages:
          _optionalInt(json, 'total_pages') ??
          (pageSize == 0 ? 1 : (total / pageSize).ceil()),
    );
  }

  final List<DistributorOrder> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
}

class DistributorOrder {
  const DistributorOrder({
    required this.logId,
    required this.logStatus,
    required this.hasAssignmentStatus,
    required this.loggedAt,
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.totalAmount,
    required this.currency,
    required this.paymentStatus,
    required this.orderStatus,
    required this.deliveryStatus,
    required this.deliveryDate,
    required this.deliveryTimeSlot,
    required this.deliveryNote,
    required this.customerNotes,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.deliveryFee,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.itemName,
    required this.quantity,
    required this.items,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.region,
    required this.landmark,
    required this.postalCode,
    required this.country,
    required this.technician,
  });

  factory DistributorOrder.fromLogJson(Map<String, Object?> log) {
    final order =
        _optionalObjectMap(log['orders']) ?? _optionalObjectMap(log['order']);
    if (order == null) {
      throw const FormatException(
        'Expected "orders" or "order" to be a JSON object.',
      );
    }
    final summary = _optionalObjectMap(order['item_summary']);
    final address = _optionalObjectMap(order['shipping_address']);
    final technicianData = _optionalObjectMap(log['technician']);
    final items = _optionalObjectList(
      order['items'],
    ).map(DistributorOrderItem.fromJson).toList(growable: false);
    final status =
        _optionalString(log, 'status') ??
        _optionalString(log, 'log_status') ??
        '';

    return DistributorOrder(
      logId: _optionalInt(log, 'log_id') ?? _requiredInt(order, 'id'),
      logStatus: status,
      hasAssignmentStatus: log.containsKey('status'),
      loggedAt:
          _optionalString(log, 'logged_at') ??
          _optionalString(order, 'created_at'),
      id: _requiredInt(order, 'id'),
      orderNumber: _requiredString(order, 'order_number'),
      orderType: _optionalString(order, 'order_type') ?? '',
      totalAmount: _optionalNum(order, 'total_amount') ?? 0,
      currency: _optionalString(order, 'currency') ?? '',
      paymentStatus: _optionalString(order, 'payment_status') ?? '',
      orderStatus: _optionalString(order, 'order_status') ?? '',
      deliveryStatus: _optionalString(order, 'delivery_status') ?? '',
      deliveryDate: _optionalString(order, 'delivery_date'),
      deliveryTimeSlot: _optionalString(order, 'delivery_time_slot'),
      deliveryNote: _optionalString(order, 'delivery_note'),
      customerNotes: _optionalString(order, 'customer_notes'),
      subtotal: _optionalNum(order, 'subtotal'),
      discountAmount: _optionalNum(order, 'discount_amount'),
      taxAmount: _optionalNum(order, 'tax_amount'),
      deliveryFee: _optionalNum(order, 'delivery_fee'),
      customerName:
          _optionalString(order, 'customer_name') ??
          _optionalString(address, 'contact_person') ??
          '',
      customerEmail: _optionalString(order, 'customer_email'),
      customerPhone:
          _optionalString(order, 'customer_phone') ??
          _optionalString(address, 'contact_phone'),
      itemName:
          _optionalString(summary, 'item_name') ??
          (items.isEmpty ? '' : items.first.itemName),
      quantity:
          _optionalInt(summary, 'quantity') ??
          (items.isEmpty ? 0 : items.first.quantity),
      items: items,
      addressLine1: _optionalString(address, 'address_line1'),
      addressLine2: _optionalString(address, 'address_line2'),
      city: _optionalString(address, 'city'),
      region:
          _optionalString(address, 'region') ??
          _optionalString(address, 'state_region'),
      landmark: _optionalString(address, 'landmark'),
      postalCode: _optionalString(address, 'postal_code'),
      country: _optionalString(address, 'country'),
      technician: technicianData == null
          ? null
          : DistributorOrderTechnician.fromJson(technicianData),
    );
  }

  final int logId;
  final String logStatus;
  final bool hasAssignmentStatus;
  final String? loggedAt;
  final int id;
  final String orderNumber;
  final String orderType;
  final num totalAmount;
  final String currency;
  final String paymentStatus;
  final String orderStatus;
  final String deliveryStatus;
  final String? deliveryDate;
  final String? deliveryTimeSlot;
  final String? deliveryNote;
  final String? customerNotes;
  final num? subtotal;
  final num? discountAmount;
  final num? taxAmount;
  final num? deliveryFee;
  final String customerName;
  final String? customerEmail;
  final String? customerPhone;
  final String itemName;
  final int quantity;
  final List<DistributorOrderItem> items;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? region;
  final String? landmark;
  final String? postalCode;
  final String? country;
  final DistributorOrderTechnician? technician;

  String get summary => itemName.isEmpty ? orderType : '$itemName × $quantity';

  JobStatus get status =>
      switch ((hasAssignmentStatus ? logStatus : deliveryStatus)
          .toUpperCase()) {
        'ACCEPTED' => JobStatus.accepted,
        'ON_THE_WAY' || 'IN_TRANSIT' => JobStatus.onTheWay,
        'COMPLETED' || 'DELIVERED' => JobStatus.completed,
        _ => JobStatus.requested,
      };

  String get statusLabel => status.label;

  bool get isCompleted {
    if (hasAssignmentStatus) {
      return logStatus.toUpperCase() == 'COMPLETED';
    }
    return orderStatus.toUpperCase() == 'COMPLETED' ||
        deliveryStatus.toUpperCase() == 'COMPLETED' ||
        deliveryStatus.toUpperCase() == 'DELIVERED';
  }

  bool get canAssign {
    if (technician != null) return false;
    if (hasAssignmentStatus) {
      return switch (logStatus.toUpperCase()) {
        'PENDING' || 'REQUESTED' => true,
        _ => false,
      };
    }
    return !isCompleted;
  }

  Color get statusBackground => switch (status) {
    JobStatus.requested => const Color(0xFFFFE5DA),
    JobStatus.accepted => const Color(0xFFB5E0FF),
    JobStatus.onTheWay => const Color(0xFFEDF6FE),
    JobStatus.completed => const Color(0xFF56E883),
  };

  Color get statusForeground => switch (status) {
    JobStatus.requested => const Color(0xFFF86118),
    JobStatus.accepted => const Color(0xFF216B9B),
    JobStatus.onTheWay => const Color(0xFF71869A),
    JobStatus.completed => const Color(0xFF187343),
  };

  String get formattedTotal {
    final amount = totalAmount % 1 == 0
        ? totalAmount.toStringAsFixed(0)
        : totalAmount.toStringAsFixed(2);
    return '${currency == 'GHS' ? 'GH¢' : currency} $amount'.trim();
  }

  String get formattedAddress => [
    addressLine1,
    addressLine2,
    city,
    region,
    postalCode,
    country,
  ].where((part) => part != null && part.trim().isNotEmpty).join(', ');
}

class DistributorOrderItem {
  const DistributorOrderItem({
    required this.itemName,
    required this.sku,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory DistributorOrderItem.fromJson(Map<String, Object?> json) {
    return DistributorOrderItem(
      itemName: _optionalString(json, 'item_name') ?? '',
      sku: _optionalString(json, 'sku') ?? '',
      quantity: _optionalInt(json, 'quantity') ?? 0,
      unitPrice: _optionalNum(json, 'unit_price') ?? 0,
      totalPrice: _optionalNum(json, 'total_price') ?? 0,
    );
  }

  final String itemName;
  final String sku;
  final int quantity;
  final num unitPrice;
  final num totalPrice;
}

class DistributorOrderTechnician {
  const DistributorOrderTechnician({
    required this.name,
    required this.email,
    required this.phone,
    required this.employeeCode,
    required this.vehicleType,
    required this.availabilityStatus,
  });

  factory DistributorOrderTechnician.fromJson(Map<String, Object?> json) {
    return DistributorOrderTechnician(
      name: _optionalString(json, 'name') ?? '',
      email: _optionalString(json, 'email') ?? '',
      phone: _optionalString(json, 'phone') ?? '',
      employeeCode: _optionalString(json, 'employee_code') ?? '',
      vehicleType: _optionalString(json, 'vehicle_type') ?? '',
      availabilityStatus: _optionalString(json, 'availability_status') ?? '',
    );
  }

  final String name;
  final String email;
  final String phone;
  final String employeeCode;
  final String vehicleType;
  final String availabilityStatus;
}

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Expected "$field" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

Map<String, Object?>? _optionalObjectMap(Object? value) {
  if (value == null) return null;
  if (value is! Map) {
    throw const FormatException('Expected a JSON object or null.');
  }
  return Map<String, Object?>.from(value);
}

List<Map<String, Object?>> _objectList(Object? value, String field) {
  if (value is! List || value.any((item) => item is! Map)) {
    throw FormatException('Expected "$field" to be a list of JSON objects.');
  }
  return value.map((item) => Map<String, Object?>.from(item as Map)).toList();
}

List<Map<String, Object?>> _optionalObjectList(Object? value) {
  if (value == null) return const [];
  return _objectList(value, 'items');
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Expected "$key" to be a non-empty string.');
  }
  return value;
}

String? _optionalString(Map<String, Object?>? json, String key) {
  final value = json?[key];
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

int? _optionalInt(Map<String, Object?>? json, String key) {
  final value = json?[key];
  if (value == null) return null;
  if (value is! int) {
    throw FormatException('Expected "$key" to be an integer or null.');
  }
  return value;
}

num? _optionalNum(Map<String, Object?>? json, String key) {
  final value = json?[key];
  if (value == null) return null;
  if (value is! num) {
    throw FormatException('Expected "$key" to be a number or null.');
  }
  return value;
}
