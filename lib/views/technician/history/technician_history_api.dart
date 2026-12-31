import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';
import '../jobs/technician_orders_api.dart';

class TechnicianHistoryApi {
  const TechnicianHistoryApi(this._client);

  final ApiClient _client;

  Future<TechnicianOrdersPage> getHistory({
    required String accessToken,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.technicianHistory,
      queryParameters: {'page': '$page', 'page_size': '$pageSize'},
      accessToken: accessToken,
    );
    if (response['status'] != true) {
      final message = response['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Unable to load technician order history.',
      );
    }

    final data = response['data'];
    if (data is! Map) {
      throw const FormatException(
        'The technician history response did not contain a data object.',
      );
    }
    return TechnicianOrdersPage.fromJson(Map<String, Object?>.from(data));
  }
}
