import '../../shared/api/api_client.dart';
import '../../shared/api/api_exception.dart';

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
    return LoginResponse(message: message, data: LoginData.fromJson(data));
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

  factory LoginData.fromJson(JsonMap json) {
    final tokenType = _requiredString(json, 'token_type').trim();
    if (tokenType.toLowerCase() != 'bearer') {
      throw const FormatException(
        'The login API returned an unsupported token type.',
      );
    }

    final affiliateProfile = json['affiliate_profile'];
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

    final user = _requiredMap(json, 'user');
    return LoginData(
      accessToken: _requiredString(json, 'access_token'),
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
    );
  }

  JsonMap toJson() => {
    'access_token': accessToken,
    'token_type': tokenType,
    'user': user.toJson(),
    'affiliate_profile': affiliateProfile,
  };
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

  JsonMap toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'user_type': userType,
    'status': status,
  };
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
