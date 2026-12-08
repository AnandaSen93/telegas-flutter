class ApiBaseUrl {
  ApiBaseUrl._();

  static const value = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mopeka.wgi-it.com',
  );

  static Uri resolve(String endpoint) {
    final configuredValue = value.trim();
    if (configuredValue.isEmpty) {
      throw StateError(
        'API_BASE_URL is empty. '
        'Pass --dart-define=API_BASE_URL=https://your-api-host to override it.',
      );
    }

    final baseUri = Uri.parse(configuredValue);
    if (!baseUri.hasScheme ||
        !const ['http', 'https'].contains(baseUri.scheme) ||
        baseUri.host.isEmpty) {
      throw FormatException(
        'API_BASE_URL must be an absolute HTTP or HTTPS URL.',
        configuredValue,
      );
    }

    return baseUri.resolve(endpoint);
  }
}
