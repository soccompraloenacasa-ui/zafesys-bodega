class ApiConfig {
  static const String baseUrl = 'https://zafesys-suite-production.up.railway.app/api/v1';

  // Timeout durations
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
