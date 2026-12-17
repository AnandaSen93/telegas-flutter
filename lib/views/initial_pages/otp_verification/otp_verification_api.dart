import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class OtpVerificationApi {
  const OtpVerificationApi(this._client);

  final ApiClient _client;

  Future<JsonMap> sendEmailVerification({required String email}) => _checked(
    _client.post(
      ApiEndpoints.sendPreRegistrationEmailVerification,
      body: {'email': email},
    ),
  );

  Future<JsonMap> resendEmailVerification({required String email}) => _checked(
    _client.post(
      ApiEndpoints.resendPreRegistrationEmailVerification,
      body: {'email': email},
    ),
  );

  Future<JsonMap> verifyEmail({required String email, required String otp}) =>
      _checked(
        _client.post(
          ApiEndpoints.verifyPreRegistrationEmail,
          body: {'email': email, 'otp': otp},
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
