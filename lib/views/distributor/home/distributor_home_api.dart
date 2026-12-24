import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class DistributorHomeApi {
  const DistributorHomeApi(this._client);

  final ApiClient _client;

  Future<DistributorHomeData> getHomepage({required String accessToken}) async {
    final response = await _client.get(
      ApiEndpoints.distributorHomepage,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load the distributor homepage.',
      );
    }

    final data = _objectMap(response['data'], 'data');
    return DistributorHomeData.fromJson(data);
  }
}

class DistributorHomeData {
  const DistributorHomeData({
    required this.distributorId,
    required this.businessName,
    required this.todayOrderCount,
    required this.pendingOrderCount,
    required this.inTransitOrderCount,
    required this.completedOrderCount,
    required this.latestUnassignedOrder,
  });

  factory DistributorHomeData.fromJson(Map<String, Object?> json) {
    return DistributorHomeData(
      distributorId: _requiredInt(json, 'distributor_id'),
      businessName: _requiredString(json, 'business_name'),
      todayOrderCount: _requiredInt(json, 'today_order_count'),
      pendingOrderCount: _requiredInt(json, 'pending_order_count'),
      inTransitOrderCount: _requiredInt(json, 'in_transit_order_count'),
      completedOrderCount: _requiredInt(json, 'completed_order_count'),
      latestUnassignedOrder: json['latest_unassigned_order'] == null
          ? null
          : DistributorHomeOrder.fromJson(
              _objectMap(
                json['latest_unassigned_order'],
                'data.latest_unassigned_order',
              ),
            ),
    );
  }

  final int distributorId;
  final String businessName;
  final int todayOrderCount;
  final int pendingOrderCount;
  final int inTransitOrderCount;
  final int completedOrderCount;
  final DistributorHomeOrder? latestUnassignedOrder;
}

class DistributorHomeOrder {
  const DistributorHomeOrder({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.totalAmount,
    required this.currency,
    required this.deliveryStatus,
    required this.deliveryDate,
    required this.deliveryTimeSlot,
    required this.itemName,
    required this.quantity,
    required this.customerName,
    required this.addressLine1,
    required this.city,
  });

  factory DistributorHomeOrder.fromJson(Map<String, Object?> json) {
    final itemSummary = _objectMap(json['item_summary'], 'item_summary');
    final shippingAddress = _objectMap(
      json['shipping_address'],
      'shipping_address',
    );
    return DistributorHomeOrder(
      id: _requiredInt(json, 'id'),
      orderNumber: _requiredString(json, 'order_number'),
      orderType: _requiredString(json, 'order_type'),
      totalAmount: _requiredNum(json, 'total_amount'),
      currency: _requiredString(json, 'currency'),
      deliveryStatus: _requiredString(json, 'delivery_status'),
      deliveryDate: _requiredString(json, 'delivery_date'),
      deliveryTimeSlot: _requiredString(json, 'delivery_time_slot'),
      itemName: _requiredString(itemSummary, 'item_name'),
      quantity: _requiredInt(itemSummary, 'quantity'),
      customerName: _requiredString(json, 'customer_name'),
      addressLine1: _requiredString(shippingAddress, 'address_line1'),
      city: _requiredString(shippingAddress, 'city'),
    );
  }

  final int id;
  final String orderNumber;
  final String orderType;
  final num totalAmount;
  final String currency;
  final String deliveryStatus;
  final String deliveryDate;
  final String deliveryTimeSlot;
  final String itemName;
  final int quantity;
  final String customerName;
  final String addressLine1;
  final String city;

  String get summary => '$itemName × $quantity';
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

num _requiredNum(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! num) {
    throw FormatException('Expected "$key" to be a number.');
  }
  return value;
}
