import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class DistributorApi {
  const DistributorApi(this._client);

  final ApiClient _client;

  Future<JsonMap> list({
    required String accessToken,
    Map<String, String>? queryParameters,
  }) => _checked(
    _client.get(
      ApiEndpoints.distributors,
      queryParameters: queryParameters,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> getNearby({
    required String accessToken,
    Map<String, String>? queryParameters,
  }) => _checked(
    _client.get(
      ApiEndpoints.nearbyDistributors,
      queryParameters: queryParameters,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> get({
    required int distributorId,
    required String accessToken,
  }) => _checked(
    _client.get(
      ApiEndpoints.distributorById(distributorId),
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> _checked(Future<JsonMap> response) async {
    final json = await response;
    if (json['status'] == false) {
      final message = json['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'The API request was not successful.',
      );
    }
    return json;
  }
}
