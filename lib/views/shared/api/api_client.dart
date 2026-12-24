// import 'dart:async';
// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;

// import '../../../shared/network/api_base_url.dart';
// import 'api_exception.dart';

// typedef JsonMap = Map<String, Object?>;

// /// Low-level HTTP client used by the feature-specific API classes.
// /// It handles base URL resolution, authentication, JSON encoding/decoding,
// /// timeouts, error conversion, and debug logging.
// class ApiClient {
//   // Creates the HTTP client and validates or derives the configured base URL.
//   ApiClient({
//     http.Client? client,
//     Uri? baseUri,
//     this.timeout = const Duration(seconds: 30),
//     this.onSuccessMessage,
//     this.onForbidden,
//   }) : _client = client ?? http.Client(),
//        _ownsClient = client == null,
//        _baseUri = _validateBaseUri(baseUri ?? ApiBaseUrl.resolve('/'));

//   final http.Client _client;
//   final bool _ownsClient;
//   final Uri _baseUri;
//   final Duration timeout;
//   final void Function(String message)? onSuccessMessage;
//   final Future<void> Function()? onForbidden;

//   // Sends an HTTP GET request and optionally adds query parameters or authentication.
//   Future<JsonMap> get(
//     String endpoint, {
//     Map<String, String>? queryParameters,
//     String? accessToken,
//   }) => _send(
//     'GET',
//     endpoint,
//     queryParameters: queryParameters,
//     accessToken: accessToken,
//   );

//   // Sends an HTTP POST request with an optional JSON body.
//   Future<JsonMap> post(String endpoint, {JsonMap? body, String? accessToken}) =>
//       _send('POST', endpoint, body: body, accessToken: accessToken);

//   // Sends an HTTP PUT request with an optional JSON body.
//   Future<JsonMap> put(String endpoint, {JsonMap? body, String? accessToken}) =>
//       _send('PUT', endpoint, body: body, accessToken: accessToken);

//   // Sends an HTTP PATCH request with an optional JSON body.
//   Future<JsonMap> patch(
//     String endpoint, {
//     JsonMap? body,
//     String? accessToken,
//   }) => _send('PATCH', endpoint, body: body, accessToken: accessToken);

//   // Sends a multipart PATCH request, commonly used to upload a profile image.
//   Future<JsonMap> patchMultipart(
//     String endpoint, {
//     required JsonMap body,
//     required String accessToken,
//     Uint8List? avatarBytes,
//     String? avatarFileName,
//   }) async {
//     // Multipart requests are used when a profile update includes an image.
//     final uri = _baseUri.resolve(endpoint);
//     final request = http.MultipartRequest('PATCH', uri)
//       ..headers['Accept'] = 'application/json';
//     request.headers['Authorization'] = 'Bearer ${accessToken.trim()}';
//     for (final entry in body.entries) {
//       request.fields[entry.key] = entry.value == null
//           ? ''
//           : entry.value is String || entry.value is num || entry.value is bool
//           ? entry.value.toString()
//           : jsonEncode(entry.value);
//     }
//     if (avatarBytes != null) {
//       request.files.add(
//         http.MultipartFile.fromBytes(
//           'avatar',
//           avatarBytes,
//           filename: avatarFileName ?? 'profile.jpg',
//         ),
//       );
//     }
//     return _sendRequest(
//       request,
//       method: 'PATCH',
//       uri: uri,
//       accessToken: accessToken,
//       body: body,
//     );
//   }

//   // Sends an HTTP DELETE request.
//   Future<JsonMap> delete(String endpoint, {String? accessToken}) =>
//       _send('DELETE', endpoint, accessToken: accessToken);

//   // Builds an ordinary HTTP request and delegates sending and response handling.
//   Future<JsonMap> _send(
//     String method,
//     String endpoint, {
//     Map<String, String>? queryParameters,
//     JsonMap? body,
//     String? accessToken,
//   }) async {
//     // Resolve the endpoint and add optional query parameters before sending.
//     final endpointUri = _baseUri.resolve(endpoint);
//     final uri = queryParameters == null
//         ? endpointUri
//         : endpointUri.replace(queryParameters: queryParameters);
//     final headers = <String, String>{
//       'Accept': 'application/json',
//       if (body != null) 'Content-Type': 'application/json',
//       if (accessToken != null && accessToken.trim().isNotEmpty)
//         'Authorization': 'Bearer ${accessToken.trim()}',
//     };
//     final request = http.Request(method, uri)..headers.addAll(headers);
//     if (body != null) {
//       request.body = jsonEncode(body);
//     }
//     return _sendRequest(
//       request,
//       method: method,
//       uri: uri,
//       accessToken: accessToken,
//       queryParameters: queryParameters,
//       body: body,
//     );
//   }

//   // Sends the request, applies timeout, parses JSON, and converts failures.
//   Future<JsonMap> _sendRequest(
//     http.BaseRequest request, {
//     required String method,
//     required Uri uri,
//     required String? accessToken,
//     Map<String, String>? queryParameters,
//     JsonMap? body,
//   }) async {
//     // Log request details before sending, but redact passwords and tokens.
//     _logRequest(
//       method,
//       uri,
//       accessToken,
//       queryParameters: queryParameters,
//       body: body,
//     );

//     late final http.StreamedResponse response;
//     late final String responseText;
//     try {
//       response = await _client.send(request).timeout(timeout);
//       responseText = await response.stream.bytesToString().timeout(timeout);
//     } on TimeoutException {
//       _logFailure(method, uri, 'The request timed out.');
//       // Convert transport-level timeout failures into an API-level error.
//       throw const ApiException(message: 'The request timed out.');
//     } on http.ClientException {
//       _logFailure(
//         method,
//         uri,
//         'Unable to connect to the server. Check your connection and try again.',
//       );
//       // Hides underlying connection details and shows a retryable message.
//       throw const ApiException(
//         message:
//             'Unable to connect to the server. Check your connection and try again.',
//       );
//     }

//     final Object? responseBody;
//     try {
//       responseBody = _decodeBody(responseText);
//     } on FormatException {
//       _logResponse(method, uri, response.statusCode, {'raw': responseText});
//       throw const FormatException('The server returned invalid JSON.');
//     }
//     _logResponse(method, uri, response.statusCode, responseBody);
//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       // HTTP status failures should include the server message when available.
//       if (response.statusCode == 403) {
//         // Clear the authenticated session and return to login.
//         await _handleForbidden();
//       }
//       throw ApiException(
//         message: _errorMessage(responseBody, response.statusCode),
//         statusCode: response.statusCode,
//         responseBody: responseBody,
//       );
//     }

//     if (responseBody is! Map) {
//       throw FormatException(
//         'Expected a JSON object in the successful API response.',
//         responseText,
//       );
//     }
//     final json = Map<String, Object?>.from(responseBody);
//     _normalizeMediaUrls(json);
//     final message = json['message'];
//     if (json['status'] != false &&
//         message is String &&
//         message.trim().isNotEmpty) {
//       // Feature UI code can display successful API messages through this hook.
//       onSuccessMessage?.call(message);
//     }
//     return json;
//   }

//   // Writes redacted request details when the app runs in debug mode.
//   void _logRequest(
//     String method,
//     Uri uri,
//     String? accessToken, {
//     Map<String, String>? queryParameters,
//     JsonMap? body,
//   }) {
//     if (!kDebugMode) return;
//     final requestParameters = <String, Object?>{};
//     if (queryParameters != null) requestParameters['query'] = queryParameters;
//     if (body != null) requestParameters['body'] = body;
//     debugPrint('[API] API Name: $method ${_safeUri(uri)}');
//     debugPrint('[API] Token: ${_maskedBearerToken(accessToken)}');
//     debugPrint(
//       '[API] Request parameters: ${jsonEncode(_redact(requestParameters))}',
//     );
//   }

//   // Writes the HTTP status and a redacted response in debug mode.
//   void _logResponse(String method, Uri uri, int statusCode, Object? body) {
//     if (!kDebugMode) return;
//     debugPrint('[API] API Name: $method ${_safeUri(uri)}');
//     debugPrint('[API] Response: $statusCode');
//     debugPrint('[API] Response parameters: ${jsonEncode(_redact(body))}');
//   }

//   // Writes transport failures that do not produce an HTTP response.
//   void _logFailure(String method, Uri uri, String message) {
//     if (!kDebugMode) return;
//     debugPrint('[API] API Name: $method ${_safeUri(uri)}');
//     debugPrint('[API] Response: $message');
//   }

//   // Recursively replaces sensitive values before they are logged.
//   Object? _redact(Object? value) {
//     // Prevent passwords, tokens, authorization headers, and API keys from
//     // appearing in debug logs.
//     if (value is Map) {
//       return value.map((key, nestedValue) {
//         return MapEntry(
//           key.toString(),
//           _isSensitiveKey(key.toString()) ? '[REDACTED]' : _redact(nestedValue),
//         );
//       });
//     }
//     if (value is List) {
//       return value.map(_redact).toList();
//     }
//     return value;
//   }

//   // Builds a debug-safe URI with sensitive query parameters removed.
//   Uri _safeUri(Uri uri) {
//     if (uri.queryParametersAll.isEmpty) return uri;
//     final safeParameters = <String, Object?>{};
//     uri.queryParametersAll.forEach((key, values) {
//       safeParameters[key] = _isSensitiveKey(key)
//           ? '[REDACTED]'
//           : values.length == 1
//           ? values.single
//           : values;
//     });
//     return uri.replace(queryParameters: safeParameters);
//   }

//   // Checks whether a key or parameter name may contain sensitive data.
//   bool _isSensitiveKey(String key) {
//     final normalizedKey = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
//     return const [
//       'authorization',
//       'token',
//       'password',
//       'secret',
//       'otp',
//       'apikey',
//     ].any(normalizedKey.contains);
//   }

//   // Produces a short, non-sensitive representation of a bearer token.
//   String _maskedBearerToken(String? token) {
//     final trimmedToken = token?.trim();
//     if (trimmedToken == null || trimmedToken.isEmpty) return 'none';
//     if (trimmedToken.length <= 8) return 'Bearer [REDACTED]';
//     return 'Bearer ${trimmedToken.substring(0, 4)}...'
//         '${trimmedToken.substring(trimmedToken.length - 4)}';
//   }

//   // Decodes a server response body into JSON or throws a format exception.
//   Object? _decodeBody(String responseText) {
//     try {
//       return jsonDecode(responseText);
//     } on FormatException {
//       throw const FormatException('The server returned invalid JSON.');
//     }
//   }

//   // Logs out the user once the server rejects the authenticated session.
//   Future<void> _handleForbidden() async {
//     if (onForbidden == null) return;
//     await onForbidden!();
//   }

//   // Finds the most useful error message from an HTTP error response.
//   String _errorMessage(Object? responseBody, int statusCode) {
//     if (responseBody is Map) {
//       for (final key in ['detail', 'message', 'error']) {
//         final value = responseBody[key];
//         if (value is String && value.trim().isNotEmpty) {
//           return value;
//         }
//         if (value is List || value is Map) {
//           return jsonEncode(value);
//         }
//       }
//     }
//     return 'Request failed with status $statusCode.';
//   }

//   // Validates that the configured API base URL is an absolute HTTP(S) URI.
//   static Uri _validateBaseUri(Uri uri) {
//     if (!uri.hasScheme ||
//         !const ['http', 'https'].contains(uri.scheme) ||
//         uri.host.isEmpty) {
//       throw FormatException('API base URL must be an absolute HTTP(S) URL.');
//     }
//     return uri;
//   }

//   void _normalizeMediaUrls(Object? value) {
//     if (value is Map) {
//       for (final entry in value.entries.toList()) {
//         if (entry.value is String &&
//             const {
//               'avatar',
//               'avatar_url',
//               'profile_image',
//               'profile_image_url',
//             }.contains(entry.key)) {
//           value[entry.key] = resolveUrl(entry.value as String);
//         } else {
//           _normalizeMediaUrls(entry.value);
//         }
//       }
//     } else if (value is List) {
//       for (final item in value) {
//         _normalizeMediaUrls(item);
//       }
//     }
//   }

//   String resolveUrl(String url) {
//     final trimmedUrl = url.trim();
//     if (trimmedUrl.isEmpty) return trimmedUrl;

//     final uri = Uri.tryParse(trimmedUrl);
//     if (uri != null &&
//         uri.hasScheme &&
//         const ['http', 'https'].contains(uri.scheme)) {
//       return trimmedUrl;
//     }
//     if (trimmedUrl.startsWith('//') && uri != null) {
//       return uri.replace(scheme: _baseUri.scheme).toString();
//     }
//     return _baseUri.resolve(trimmedUrl).toString();
//   }

//   // Releases the underlying HTTP client when this instance owns it.
//   void close() {
//     if (_ownsClient) {
//       _client.close();
//     }
//   }
// }

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../shared/network/api_base_url.dart';
import 'api_exception.dart';

typedef JsonMap = Map<String, Object?>;

/// Low-level HTTP client used by feature-specific API classes.
///
/// Handles:
/// - Base URL resolution
/// - Authentication
/// - JSON encoding/decoding
/// - Request timeouts
/// - Error conversion
/// - Complete debug request/response logging
class ApiClient {
  ApiClient({
    http.Client? client,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 30),
    this.onSuccessMessage,
    this.onForbidden,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _baseUri = _validateBaseUri(baseUri ?? ApiBaseUrl.resolve('/'));

  final http.Client _client;
  final bool _ownsClient;
  final Uri _baseUri;
  final Duration timeout;

  final void Function(String message)? onSuccessMessage;
  final Future<void> Function()? onForbidden;

  // ------------------------------------------------------------
  // HTTP METHODS
  // ------------------------------------------------------------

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

  Future<JsonMap> delete(String endpoint, {String? accessToken}) =>
      _send('DELETE', endpoint, accessToken: accessToken);

  // ------------------------------------------------------------
  // MULTIPART PATCH
  // ------------------------------------------------------------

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

  // ------------------------------------------------------------
  // SEND REQUEST
  // ------------------------------------------------------------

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

  // ------------------------------------------------------------
  // SEND AND HANDLE RESPONSE
  // ------------------------------------------------------------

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
      _logFailure(method, uri, 'The request timed out.');

      throw const ApiException(message: 'The request timed out.');
    } on http.ClientException {
      _logFailure(
        method,
        uri,
        'Unable to connect to the server. '
        'Check your connection and try again.',
      );

      throw const ApiException(
        message:
            'Unable to connect to the server. '
            'Check your connection and try again.',
      );
    }

    final Object? responseBody;

    try {
      responseBody = _decodeBody(responseText);
    } on FormatException {
      _logResponse(method, uri, response.statusCode, {'raw': responseText});

      throw const FormatException('The server returned invalid JSON.');
    }

    // Print complete response before processing it.
    _logResponse(method, uri, response.statusCode, responseBody);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401) {
        await _handleForbidden();
      }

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

    _normalizeMediaUrls(json);

    final message = json['message'];

    if (json['status'] != false &&
        message is String &&
        message.trim().isNotEmpty) {
      onSuccessMessage?.call(message);
    }

    return json;
  }

  // ------------------------------------------------------------
  // REQUEST LOGGING
  // ------------------------------------------------------------

  void _logRequest(
    String method,
    Uri uri,
    String? accessToken, {
    Map<String, String>? queryParameters,
    JsonMap? body,
  }) {
    if (!kDebugMode) return;

    final requestParameters = <String, Object?>{};

    if (queryParameters != null) {
      requestParameters['query'] = queryParameters;
    }

    if (body != null) {
      requestParameters['body'] = body;
    }

    _logSection('REQUEST', {
      'API Name': '$method ${_safeUri(uri)}',
      'Token': _maskedBearerToken(accessToken),
      'Request parameters': _redact(requestParameters),
    });
  }

  // ------------------------------------------------------------
  // RESPONSE LOGGING
  // ------------------------------------------------------------

  void _logResponse(String method, Uri uri, int statusCode, Object? body) {
    if (!kDebugMode) return;

    _logSection('RESPONSE', {
      'API Name': '$method ${_safeUri(uri)}',
      'Status Code': statusCode,
      'Response parameters': _redact(body),
    });
  }

  // ------------------------------------------------------------
  // FAILURE LOGGING
  // ------------------------------------------------------------

  void _logFailure(String method, Uri uri, String message) {
    if (!kDebugMode) return;

    _logSection('FAILURE', {
      'API Name': '$method ${_safeUri(uri)}',
      'Error': message,
    });
  }

  // ------------------------------------------------------------
  // COMPLETE JSON LOGGER
  // ------------------------------------------------------------

  /// Prints formatted JSON in small chunks.
  ///
  /// This prevents large API responses from being truncated
  /// by the debug console's per-message output limit.
  void _logSection(String section, Map<String, Object?> data) {
    if (!kDebugMode) return;

    final formattedJson = const JsonEncoder.withIndent('  ').convert(data);

    final message =
        '''
============================================================
[API $section]
============================================================
$formattedJson
============================================================
[END API $section]
============================================================
''';

    _printLongLog(message);
  }

  /// Splits long messages into smaller chunks.
  ///
  /// Uses debugPrintSynchronously to avoid debugPrint's
  /// normal throttling queue.
  void _printLongLog(String message) {
    if (!kDebugMode) return;

    const int chunkSize = 800;

    final runes = message.runes.toList();

    for (int i = 0; i < runes.length; i += chunkSize) {
      final end = (i + chunkSize < runes.length) ? i + chunkSize : runes.length;

      final chunk = String.fromCharCodes(runes.sublist(i, end));

      debugPrintSynchronously(chunk, wrapWidth: 800);
    }
  }

  // ------------------------------------------------------------
  // SENSITIVE DATA REDACTION
  // ------------------------------------------------------------

  /// Recursively redacts sensitive fields.
  Object? _redact(Object? value) {
    if (value is Map) {
      return value.map((key, nestedValue) {
        final keyName = key.toString();

        return MapEntry(
          keyName,
          _isSensitiveKey(keyName) ? '[REDACTED]' : _redact(nestedValue),
        );
      });
    }

    if (value is List) {
      return value.map(_redact).toList();
    }

    return value;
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
      'privatekey',
    ].any(normalizedKey.contains);
  }

  // ------------------------------------------------------------
  // TOKEN LOGGING
  // ------------------------------------------------------------

  /// Never print the complete authentication token.
  String _maskedBearerToken(String? token) {
    final trimmedToken = token?.trim();

    if (trimmedToken == null || trimmedToken.isEmpty) {
      return 'none';
    }

    if (trimmedToken.length <= 8) {
      return 'Bearer [REDACTED]';
    }

    return 'Bearer ${trimmedToken.substring(0, 4)}...'
        '${trimmedToken.substring(trimmedToken.length - 4)}';
  }

  // ------------------------------------------------------------
  // SAFE URI
  // ------------------------------------------------------------

  Uri _safeUri(Uri uri) {
    if (uri.queryParametersAll.isEmpty) {
      return uri;
    }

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

  // ------------------------------------------------------------
  // JSON DECODING
  // ------------------------------------------------------------

  Object? _decodeBody(String responseText) {
    try {
      return jsonDecode(responseText);
    } on FormatException {
      throw const FormatException('The server returned invalid JSON.');
    }
  }

  // ------------------------------------------------------------
  // FORBIDDEN HANDLER
  // ------------------------------------------------------------

  Future<void> _handleForbidden() async {
    if (onForbidden == null) return;

    await onForbidden!();
  }

  // ------------------------------------------------------------
  // ERROR MESSAGE
  // ------------------------------------------------------------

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

  // ------------------------------------------------------------
  // BASE URL VALIDATION
  // ------------------------------------------------------------

  static Uri _validateBaseUri(Uri uri) {
    if (!uri.hasScheme ||
        !const ['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      throw FormatException('API base URL must be an absolute HTTP(S) URL.');
    }

    return uri;
  }

  // ------------------------------------------------------------
  // MEDIA URL NORMALIZATION
  // ------------------------------------------------------------

  void _normalizeMediaUrls(Object? value) {
    if (value is Map) {
      for (final entry in value.entries.toList()) {
        if (entry.value is String &&
            const {
              'avatar',
              'avatar_url',
              'profile_image',
              'profile_image_url',
            }.contains(entry.key)) {
          value[entry.key] = resolveUrl(entry.value as String);
        } else {
          _normalizeMediaUrls(entry.value);
        }
      }
    } else if (value is List) {
      for (final item in value) {
        _normalizeMediaUrls(item);
      }
    }
  }

  String resolveUrl(String url) {
    final trimmedUrl = url.trim();

    if (trimmedUrl.isEmpty) return trimmedUrl;

    final uri = Uri.tryParse(trimmedUrl);

    if (uri != null &&
        uri.hasScheme &&
        const ['http', 'https'].contains(uri.scheme)) {
      return trimmedUrl;
    }

    if (trimmedUrl.startsWith('//') && uri != null) {
      return uri.replace(scheme: _baseUri.scheme).toString();
    }

    return _baseUri.resolve(trimmedUrl).toString();
  }

  // ------------------------------------------------------------
  // CLOSE CLIENT
  // ------------------------------------------------------------

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
