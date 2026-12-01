/// GNews configuration.
///
/// The API key is injected at build time so it never lands in source control:
///   flutter run --dart-define=GNEWS_API_KEY=your_key
abstract final class ApiConfig {
  static const String baseUrl = 'https://gnews.io/api/v4';
  static const String apiKey = String.fromEnvironment('GNEWS_API_KEY');

  /// Defaults for headlines and search. Change to e.g. 'us' / 'en'.
  static const String country = 'in';
  static const String language = 'en';

  /// GNews free tier returns at most 10 articles per request.
  static const int pageSize = 10;

  static bool get hasApiKey => apiKey.isNotEmpty;
}
