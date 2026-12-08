import 'dart:typed_data';

import 'api_client.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';
import 'login_response.dart';

class AppApi {
  const AppApi(this._client);

  final ApiClient _client;

  Future<LoginResponse> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.login,
      body: {'email_or_phone': emailOrPhone, 'password': password},
    );
    return LoginResponse.fromJson(response);
  }

  Future<JsonMap> sendPreRegistrationEmailVerification({
    required String email,
  }) => _checked(
    _client.post(
      ApiEndpoints.sendPreRegistrationEmailVerification,
      body: {'email': email},
    ),
  );

  Future<JsonMap> resendPreRegistrationEmailVerification({
    required String email,
  }) => _checked(
    _client.post(
      ApiEndpoints.resendPreRegistrationEmailVerification,
      body: {'email': email},
    ),
  );

  Future<JsonMap> verifyPreRegistrationEmail({
    required String email,
    required String otp,
  }) => _checked(
    _client.post(
      ApiEndpoints.verifyPreRegistrationEmail,
      body: {'email': email, 'otp': otp},
    ),
  );

  Future<JsonMap> getAffiliatePartnerTypes() =>
      _checked(_client.get(ApiEndpoints.affiliatePartnerTypes));

  Future<JsonMap> register({required JsonMap body}) =>
      _checked(_client.post(ApiEndpoints.register, body: body));

  Future<JsonMap> sendLoginOtp({
    required int roleId,
    required String email,
    required String password,
  }) => _checked(
    _client.post(
      ApiEndpoints.sendOtp,
      body: {'role_id': roleId, 'email': email, 'password': password},
    ),
  );

  Future<JsonMap> verifyLoginOtp({
    required String email,
    required String otp,
  }) => _checked(
    _client.post(ApiEndpoints.verifyOtp, body: {'email': email, 'otp': otp}),
  );

  Future<JsonMap> forgotPassword({required String email}) => _checked(
    _client.post(ApiEndpoints.forgotPassword, body: {'email': email}),
  );

  Future<JsonMap> changePassword({
    required String accessToken,
    required JsonMap body,
  }) => _checked(
    _client.post(
      ApiEndpoints.changePassword,
      body: body,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> getProfile({required String accessToken}) =>
      _checked(_client.get(ApiEndpoints.profile, accessToken: accessToken));

  Future<JsonMap> updateProfile({
    required String accessToken,
    required JsonMap body,
    Uint8List? avatarBytes,
    String? avatarFileName,
  }) => _checked(
    avatarBytes == null
        ? _client.patch(
            ApiEndpoints.profile,
            body: body,
            accessToken: accessToken,
          )
        : _client.patchMultipart(
            ApiEndpoints.profile,
            body: body,
            accessToken: accessToken,
            avatarBytes: avatarBytes,
            avatarFileName: avatarFileName,
          ),
  );

  Future<JsonMap> replaceProfile({
    required String accessToken,
    required JsonMap body,
  }) => _checked(
    _client.put(ApiEndpoints.profile, body: body, accessToken: accessToken),
  );

  Future<JsonMap> listDistributors({
    required String accessToken,
    Map<String, String>? queryParameters,
  }) => _checked(
    _client.get(
      ApiEndpoints.distributors,
      queryParameters: queryParameters,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> getNearbyDistributors({
    required String accessToken,
    Map<String, String>? queryParameters,
  }) => _checked(
    _client.get(
      ApiEndpoints.nearbyDistributors,
      queryParameters: queryParameters,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> getDistributor({
    required int distributorId,
    required String accessToken,
  }) => _checked(
    _client.get(
      ApiEndpoints.distributorById(distributorId),
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> getAffiliateProfile({required String accessToken}) =>
      _checked(
        _client.get(ApiEndpoints.affiliateProfile, accessToken: accessToken),
      );

  Future<JsonMap> createCustomer({
    required String accessToken,
    required JsonMap body,
  }) => _checked(
    _client.post(ApiEndpoints.customers, body: body, accessToken: accessToken),
  );

  Future<JsonMap> listCustomers({
    required String accessToken,
    Map<String, String>? queryParameters,
  }) => _checked(
    _client.get(
      ApiEndpoints.customers,
      queryParameters: queryParameters,
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> getCustomer({
    required int customerId,
    required String accessToken,
  }) => _checked(
    _client.get(
      ApiEndpoints.customerById(customerId),
      accessToken: accessToken,
    ),
  );

  Future<JsonMap> updateCustomer({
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

  Future<JsonMap> replaceCustomer({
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

  Future<JsonMap> getRoles() => _checked(_client.get(ApiEndpoints.roles));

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
