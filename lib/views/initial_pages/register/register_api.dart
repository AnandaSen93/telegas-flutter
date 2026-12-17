import '../../../shared/network/api_endpoints.dart';
import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

class RegisterApi {
  const RegisterApi(this._client);

  final ApiClient _client;

  Future<JsonMap> sendPreRegistrationEmailVerification({
    required String email,
  }) => _checked(
    _client.post(
      ApiEndpoints.sendPreRegistrationEmailVerification,
      body: {'email': email},
    ),
  );

  Future<JsonMap> getAffiliatePartnerTypes() =>
      _checked(_client.get(ApiEndpoints.affiliatePartnerTypes));

  Future<JsonMap> getRoles() => _checked(_client.get(ApiEndpoints.roles));

  Future<JsonMap> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required String userType,
    String? partnerType,
    required bool termsAccepted,
  }) {
    final body = <String, Object?>{
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'confirm_password': confirmPassword,
      'user_type': userType,
      'terms_accepted': termsAccepted,
    };
    if (partnerType != null && partnerType.isNotEmpty) {
      body['partner_type'] = partnerType;
    }
    return _checked(_client.post(ApiEndpoints.register, body: body));
  }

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
