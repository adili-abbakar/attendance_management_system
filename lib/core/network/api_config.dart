class ApiConfig {
  ApiConfig._();

  // Base URL of the Laravel API.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  static const Duration requestTimeout = Duration(seconds: 30);

  // Validated base URL.
  static Uri get baseUri {
    final uri = Uri.tryParse(baseUrl);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw FormatException('Invalid API base URL: $baseUrl');
    }

    // Ensure the URL ends with a slash.
    // This makes resolving API paths predictable.
    final normalizedPath = uri.path.endsWith('/') ? uri.path : '${uri.path}/';

    return uri.replace(path: normalizedPath);
  }
}
