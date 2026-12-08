import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_base_url.dart';
import 'api_exception.dart';

typedef JsonMap = Map<String, Object?>;

class ApiClient {
  ApiClient({
    http.Client? client,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 30),
    this.onSuccessMessage,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _baseUri = _validateBaseUri(baseUri ?? ApiBaseUrl.resolve('/'));

  final http.Client _client;
  final bool _ownsClient;
  final Uri _baseUri;
  final Duration timeout;
  final void Function(String message)? onSuccessMessage;

  Future<JsonMap> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    String? accessToken,
  }) => _send(
    'GET',
    endpoint,
    queryParameters: queryParameters,
    accessToken: accessToken,
  );

  Future<JsonMap> post(String endpoint, {JsonMap? body, String? accessToken}) =>
      _send('POST', endpoint, body: body, accessToken: accessToken);

  Future<JsonMap> put(String endpoint, {JsonMap? body, String? accessToken}) =>
      _send('PUT', endpoint, body: body, accessToken: accessToken);

  Future<JsonMap> patch(
    String endpoint, {
    JsonMap? body,
    String? accessToken,
  }) => _send('PATCH', endpoint, body: body, accessToken: accessToken);

  Future<JsonMap> patchMultipart(
    String endpoint, {
    required JsonMap body,
    required String accessToken,
    Uint8List? avatarBytes,
    String? avatarFileName,
  }) async {
    final uri = _baseUri.resolve(endpoint);
    final request = http.MultipartRequest('PATCH', uri)
      ..headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer ${accessToken.trim()}';
    for (final entry in body.entries) {
      request.fields[entry.key] = entry.value == null
          ? ''
          : entry.value is String || entry.value is num || entry.value is bool
          ? entry.value.toString()
          : jsonEncode(entry.value);
    }
    if (avatarBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'avatar',
          avatarBytes,
          filename: avatarFileName ?? 'profile.jpg',
        ),
      );
    }
    return _sendRequest(
      request,
      method: 'PATCH',
      uri: uri,
      accessToken: accessToken,
      body: body,
    );
  }

  Future<JsonMap> delete(String endpoint, {String? accessToken}) =>
      _send('DELETE', endpoint, accessToken: accessToken);

  Future<JsonMap> _send(
    String method,
    String endpoint, {
    Map<String, String>? queryParameters,
    JsonMap? body,
    String? accessToken,
  }) async {
    final endpointUri = _baseUri.resolve(endpoint);
    final uri = queryParameters == null
        ? endpointUri
        : endpointUri.replace(queryParameters: queryParameters);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (accessToken != null && accessToken.trim().isNotEmpty)
        'Authorization': 'Bearer ${accessToken.trim()}',
    };
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }
    return _sendRequest(
      request,
      method: method,
      uri: uri,
      accessToken: accessToken,
      queryParameters: queryParameters,
      body: body,
    );
  }

  Future<JsonMap> _sendRequest(
    http.BaseRequest request, {
    required String method,
    required Uri uri,
    required String? accessToken,
    Map<String, String>? queryParameters,
    JsonMap? body,
  }) async {
    _logRequest(
      method,
      uri,
      accessToken,
      queryParameters: queryParameters,
      body: body,
    );

    late final http.StreamedResponse response;
    late final String responseText;
    try {
      response = await _client.send(request).timeout(timeout);
      responseText = await response.stream.bytesToString().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(message: 'The request timed out.');
    } on http.ClientException {
      throw const ApiException(
        message:
            'Unable to connect to the server. Check your connection and try again.',
      );
    }

    final responseBody = _decodeBody(responseText);
    _logResponse(method, uri, response.statusCode, responseBody);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        message: _errorMessage(responseBody, response.statusCode),
        statusCode: response.statusCode,
        responseBody: responseBody,
      );
    }

    if (responseBody is! Map) {
      throw FormatException(
        'Expected a JSON object in the successful API response.',
        responseText,
      );
    }
    final json = Map<String, Object?>.from(responseBody);
    final message = json['message'];
    if (json['status'] != false &&
        message is String &&
        message.trim().isNotEmpty) {
      onSuccessMessage?.call(message);
    }
    return json;
  }

  void _logRequest(
    String method,
    Uri uri,
    String? accessToken, {
    Map<String, String>? queryParameters,
    JsonMap? body,
  }) {
    if (!kDebugMode) return;
    final requestParameters = <String, Object?>{};
    if (queryParameters != null) requestParameters['query'] = queryParameters;
    if (body != null) requestParameters['body'] = body;
    debugPrint('[API] $method ${_safeUri(uri)}');
    debugPrint('[API] Authentication: ${_maskedBearerToken(accessToken)}');
    debugPrint(
      '[API] Request parameters: ${jsonEncode(_redact(requestParameters))}',
    );
  }

  void _logResponse(String method, Uri uri, int statusCode, Object? body) {
    if (!kDebugMode) return;
    debugPrint('[API] $method ${_safeUri(uri)} -> $statusCode');
    debugPrint('[API] Response parameters: ${jsonEncode(_redact(body))}');
  }

  Object? _redact(Object? value) {
    if (value is Map) {
      return value.map((key, nestedValue) {
        return MapEntry(
          key.toString(),
          _isSensitiveKey(key.toString()) ? '[REDACTED]' : _redact(nestedValue),
        );
      });
    }
    if (value is List) {
      return value.map(_redact).toList();
    }
    return value;
  }

  Uri _safeUri(Uri uri) {
    if (uri.queryParametersAll.isEmpty) return uri;
    final safeParameters = <String, Object?>{};
    uri.queryParametersAll.forEach((key, values) {
      safeParameters[key] = _isSensitiveKey(key)
          ? '[REDACTED]'
          : values.length == 1
          ? values.single
          : values;
    });
    return uri.replace(queryParameters: safeParameters);
  }

  bool _isSensitiveKey(String key) {
    final normalizedKey = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    return const [
      'authorization',
      'token',
      'password',
      'secret',
      'otp',
      'apikey',
    ].any(normalizedKey.contains);
  }

  String _maskedBearerToken(String? token) {
    final trimmedToken = token?.trim();
    if (trimmedToken == null || trimmedToken.isEmpty) return 'none';
    if (trimmedToken.length <= 8) return 'Bearer [REDACTED]';
    return 'Bearer ${trimmedToken.substring(0, 4)}...'
        '${trimmedToken.substring(trimmedToken.length - 4)}';
  }

  Object? _decodeBody(String responseText) {
    try {
      return jsonDecode(responseText);
    } on FormatException {
      throw const FormatException('The server returned invalid JSON.');
    }
  }

  String _errorMessage(Object? responseBody, int statusCode) {
    if (responseBody is Map) {
      for (final key in ['detail', 'message', 'error']) {
        final value = responseBody[key];
        if (value is String && value.trim().isNotEmpty) {
          return value;
        }
        if (value is List || value is Map) {
          return jsonEncode(value);
        }
      }
    }
    return 'Request failed with status $statusCode.';
  }

  static Uri _validateBaseUri(Uri uri) {
    if (!uri.hasScheme ||
        !const ['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      throw FormatException('API base URL must be an absolute HTTP(S) URL.');
    }
    return uri;
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
