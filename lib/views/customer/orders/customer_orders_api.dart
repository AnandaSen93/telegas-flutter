import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';
import 'customer_orders_provider.dart';

class CustomerOrdersApi {
  const CustomerOrdersApi(this._client);

  final ApiClient _client;

  Future<List<CustomerOrder>> getOrders({required String? accessToken}) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }

    final response = await _client.get(
      ApiEndpoints.customerOrders,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load your orders.',
      );
    }

    Object? orders = response['data'] ?? response['orders'];
    if (orders is Map) {
      orders = orders['items'] ?? orders['orders'] ?? orders['data'];
    }
    if (orders is! List) {
      throw const FormatException('Expected the orders response to be a list.');
    }

    return orders
        .map((item) => _parseOrder(_objectMap(item)))
        .toList(growable: false);
  }
}

CustomerOrder _parseOrder(Map<String, Object?> json) {
  final summary = _objectMap(json['item_summary']);
  return CustomerOrder.fromOrderData(
    orderId: _requiredInt(json, 'id'),
    orderNumber: _requiredString(json, 'order_number'),
    itemName: _requiredString(summary, 'item_name'),
    orderStatus: _requiredString(json, 'order_status'),
    deliveryStatus: _requiredString(json, 'delivery_status'),
  );
}

Map<String, Object?> _objectMap(Object? value) {
  if (value is! Map) {
    throw const FormatException('Expected an order to be an object.');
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
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be an integer.');
}
