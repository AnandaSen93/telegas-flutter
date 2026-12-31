import '../../../../shared/network/api_endpoints.dart';
import '../../../shared/api/api_client.dart';
import '../../../shared/api/api_exception.dart';

class EstatePartnerEarningsApi {
  const EstatePartnerEarningsApi(this._client);

  final ApiClient _client;

  Future<EstateEarningsResponse> getEarnings({
    required String accessToken,
  }) async {
    final response = await _client.get(
      ApiEndpoints.estateManagerEarningAndSettlementLogs,
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load estate earnings.',
      );
    }
    return EstateEarningsResponse.fromJson(
      _objectMap(response['data'], 'data'),
    );
  }
}

class EstateEarningsResponse {
  const EstateEarningsResponse({
    required this.totalCommission,
    required this.totalSettled,
    required this.pendingSettlement,
    required this.logs,
  });

  factory EstateEarningsResponse.fromJson(Map<String, Object?> json) {
    final logs = json['logs'];
    if (logs is! List) {
      throw const FormatException('Expected "logs" to be a JSON array.');
    }
    return EstateEarningsResponse(
      totalCommission: _requiredDouble(json, 'total_commission'),
      totalSettled: _requiredDouble(json, 'total_settled'),
      pendingSettlement: _requiredDouble(json, 'pending_settlement'),
      logs: logs
          .map(
            (log) => EstateEarningLog.fromJson(_objectMap(log, 'earning log')),
          )
          .toList(growable: false),
    );
  }

  final double totalCommission;
  final double totalSettled;
  final double pendingSettlement;
  final List<EstateEarningLog> logs;
}

class EstateEarningLog {
  const EstateEarningLog({
    required this.logType,
    required this.id,
    required this.amount,
    required this.dateTime,
    required this.totalEarning,
    this.orderId,
    this.customerId,
    this.customerName,
    this.productType,
    this.productId,
    this.itemName,
    this.quantity,
    this.purchaseAmount,
    this.commissionPercentSnapshot,
    this.estateId,
    this.settlementAmount,
    this.settledAmount,
    this.pendingAmount,
  });

  factory EstateEarningLog.fromJson(Map<String, Object?> json) =>
      EstateEarningLog(
        logType: _requiredString(json, 'log_type'),
        id: _requiredInt(json, 'id'),
        amount: _requiredDouble(json, 'amount'),
        dateTime: _requiredString(json, 'date_time'),
        totalEarning: _requiredDouble(json, 'total_earning'),
        orderId: _optionalInt(json, 'order_id'),
        customerId: _optionalInt(json, 'customer_id'),
        customerName: _optionalString(json, 'customer_name'),
        productType: _optionalString(json, 'product_type'),
        productId: _optionalInt(json, 'product_id'),
        itemName: _optionalString(json, 'item_name'),
        quantity: _optionalInt(json, 'quantity'),
        purchaseAmount: _optionalDouble(json, 'purchase_amount'),
        commissionPercentSnapshot: _optionalDouble(
          json,
          'commission_percent_snapshot',
        ),
        estateId: _optionalInt(json, 'estate_id'),
        settlementAmount: _optionalDouble(json, 'settlement_amount'),
        settledAmount: _optionalDouble(json, 'settled_amount'),
        pendingAmount: _optionalDouble(json, 'pending_amount'),
      );

  final String logType;
  final int id;
  final double amount;
  final String dateTime;
  final double totalEarning;
  final int? orderId;
  final int? customerId;
  final String? customerName;
  final String? productType;
  final int? productId;
  final String? itemName;
  final int? quantity;
  final double? purchaseAmount;
  final double? commissionPercentSnapshot;
  final int? estateId;
  final double? settlementAmount;
  final double? settledAmount;
  final double? pendingAmount;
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

int? _optionalInt(Map<String, Object?> json, String key) {
  final value = json[key];
  return value is int ? value : null;
}

double _requiredDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value.toDouble();
  if (value is double) return value;
  throw FormatException('Expected "$key" to be a number.');
}

double? _optionalDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value.toDouble();
  return value is double ? value : null;
}
