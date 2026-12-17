import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';
import 'login_response.dart';

class LoginApi {
  const LoginApi(this._client);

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

  Future<JsonMap> forgotPassword({required String email}) => _checked(
    _client.post(ApiEndpoints.forgotPassword, body: {'email': email}),
  );

  Future<JsonMap> sendOtp({
    required int roleId,
    required String email,
    required String password,
  }) => _checked(
    _client.post(
      ApiEndpoints.sendOtp,
      body: {'role_id': roleId, 'email': email, 'password': password},
    ),
  );

  Future<JsonMap> verifyOtp({required String email, required String otp}) =>
      _checked(
        _client.post(
          ApiEndpoints.verifyOtp,
          body: {'email': email, 'otp': otp},
        ),
      );

  Future<JsonMap> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) => _checked(
    _client.post(
      ApiEndpoints.changePassword,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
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
