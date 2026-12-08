import 'api_client.dart';
import 'api_exception.dart';

class LoginResponse {
  const LoginResponse({required this.message, required this.data});

  final String message;
  final LoginData data;

  factory LoginResponse.fromJson(JsonMap json) {
    if (json['status'] != true) {
      final message = json['message'];
      throw ApiException(
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'Login failed.',
      );
    }

    final message = _requiredString(json, 'message');
    final data = _requiredMap(json, 'data');
    final user = _requiredMap(data, 'user');
    final tokenType = _requiredString(data, 'token_type').trim();
    if (tokenType.toLowerCase() != 'bearer') {
      throw const FormatException(
        'The login API returned an unsupported token type.',
      );
    }
    final affiliateProfile = data['affiliate_profile'];
    final JsonMap? parsedAffiliateProfile;
    if (affiliateProfile == null) {
      parsedAffiliateProfile = null;
    } else if (affiliateProfile is Map) {
      parsedAffiliateProfile = Map<String, Object?>.from(affiliateProfile);
    } else {
      throw const FormatException(
        'Expected affiliate_profile to be an object or null.',
      );
    }

    return LoginResponse(
      message: message,
      data: LoginData(
        accessToken: _requiredString(data, 'access_token'),
        tokenType: tokenType,
        user: LoginUser(
          id: _requiredInt(user, 'id'),
          name: _requiredString(user, 'name'),
          email: _requiredString(user, 'email'),
          phone: _requiredString(user, 'phone'),
          userType: _requiredString(user, 'user_type'),
          status: _requiredString(user, 'status'),
        ),
        affiliateProfile: parsedAffiliateProfile,
      ),
    );
  }
}

class LoginData {
  const LoginData({
    required this.accessToken,
    required this.tokenType,
    required this.user,
    required this.affiliateProfile,
  });

  final String accessToken;
  final String tokenType;
  final LoginUser user;
  final JsonMap? affiliateProfile;
}

class LoginUser {
  const LoginUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.userType,
    required this.status,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String userType;
  final String status;
}

String _requiredString(JsonMap json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Expected "$key" to be a non-empty string.');
  }
  return value;
}

int _requiredInt(JsonMap json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('Expected "$key" to be an integer.');
  }
  return value;
}

JsonMap _requiredMap(JsonMap json, String key) {
  final value = json[key];
  if (value is! Map) {
    throw FormatException('Expected "$key" to be a JSON object.');
  }
  return Map<String, Object?>.from(value);
}
