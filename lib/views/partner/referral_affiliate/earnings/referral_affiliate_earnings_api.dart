import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class ReferralAffiliateEarningsApi {
  const ReferralAffiliateEarningsApi(this._client);

  final ApiClient _client;

  Future<AffiliateEarningsResponse> getEarnings({
    required String accessToken,
  }) async {
    final response = await _client.get(
      ApiEndpoints.affiliateEarningAndSettlementLogs,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load affiliate earnings.',
      );
    }
    return AffiliateEarningsResponse.fromJson(
      _objectMap(response['data'], 'data'),
    );
  }
}

class AffiliateEarningsResponse {
  const AffiliateEarningsResponse({
    required this.totalCommission,
    required this.totalSettled,
    required this.pendingSettlement,
    required this.logs,
  });

  factory AffiliateEarningsResponse.fromJson(Map<String, Object?> json) {
    final logs = json['logs'];
    if (logs is! List) {
      throw const FormatException('Expected "logs" to be a JSON array.');
    }
    return AffiliateEarningsResponse(
      totalCommission: _requiredDouble(json, 'total_commission'),
      totalSettled: _requiredDouble(json, 'total_settled'),
      pendingSettlement: _requiredDouble(json, 'pending_settlement'),
      logs: logs
          .map(
            (log) =>
                AffiliateEarningLog.fromJson(_objectMap(log, 'earning log')),
          )
          .toList(growable: false),
    );
  }

  final double totalCommission;
  final double totalSettled;
  final double pendingSettlement;
  final List<AffiliateEarningLog> logs;
}

class AffiliateEarningLog {
  const AffiliateEarningLog({
    required this.logType,
    required this.id,
    required this.amount,
    required this.dateTime,
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.productType,
    required this.productId,
    required this.itemName,
    required this.quantity,
    required this.purchaseAmount,
    required this.commissionPercentSnapshot,
    required this.totalEarning,
  });

  factory AffiliateEarningLog.fromJson(Map<String, Object?> json) =>
      AffiliateEarningLog(
        logType: _requiredString(json, 'log_type'),
        id: _requiredInt(json, 'id'),
        amount: _requiredDouble(json, 'amount'),
        dateTime: _requiredString(json, 'date_time'),
        orderId: _requiredInt(json, 'order_id'),
        customerId: _requiredInt(json, 'customer_id'),
        customerName: _requiredString(json, 'customer_name'),
        productType: _requiredString(json, 'product_type'),
        productId: _requiredInt(json, 'product_id'),
        itemName: _requiredString(json, 'item_name'),
        quantity: _requiredInt(json, 'quantity'),
        purchaseAmount: _requiredDouble(json, 'purchase_amount'),
        commissionPercentSnapshot: _requiredDouble(
          json,
          'commission_percent_snapshot',
        ),
        totalEarning: _requiredDouble(json, 'total_earning'),
      );

  final String logType;
  final int id;
  final double amount;
  final String dateTime;
  final int orderId;
  final int customerId;
  final String customerName;
  final String productType;
  final int productId;
  final String itemName;
  final int quantity;
  final double purchaseAmount;
  final double commissionPercentSnapshot;
  final double totalEarning;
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

double _requiredDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value.toDouble();
  if (value is double) return value;
  throw FormatException('Expected "$key" to be a number.');
}
