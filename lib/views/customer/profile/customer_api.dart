import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class CustomerApi {
  const CustomerApi(this._client);

  final ApiClient _client;

  Future<JsonMap> create({
    required String accessToken,
    required JsonMap body,
  }) => _checked(
    _client.post(ApiEndpoints.customers, body: body, accessToken: accessToken),
  );

  Future<JsonMap> list({
    required String accessToken,
    Map<String, String>? queryParameters,
  }) => _checked(
    _client.get(
      ApiEndpoints.customers,
      queryParameters: queryParameters,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> get({required int customerId, required String accessToken}) =>
      _checked(
        _client.get(
          ApiEndpoints.customerById(customerId),
          accessToken: accessToken,
        ),
      );

  Future<JsonMap> update({
    required int customerId,
    required String accessToken,
    required JsonMap body,
  }) => _checked(
    _client.patch(
      ApiEndpoints.customerById(customerId),
      body: body,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> replace({
    required int customerId,
    required String accessToken,
    required JsonMap body,
  }) => _checked(
    _client.put(
      ApiEndpoints.customerById(customerId),
      body: body,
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
