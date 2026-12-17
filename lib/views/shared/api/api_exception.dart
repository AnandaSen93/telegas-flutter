class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.responseBody,
  });

  final String message;
  final int? statusCode;
  final Object? responseBody;

  @override
  String toString() =>
      statusCode == null ? message : 'API error ($statusCode): $message';
}
