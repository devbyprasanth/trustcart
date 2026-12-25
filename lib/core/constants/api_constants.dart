/// Central configuration for data sources and API endpoints.
///
/// To connect a real backend API in the future:
/// 1. Set [baseUrl] to your production API URL.
/// 2. Switch [useLocalSampleData] to `false` (or override [apiClientProvider]).
class ApiConstants {
  const ApiConstants._();

  static const String appName = 'TrustCart';

  /// Toggle between the external local JSON sample file and a live REST API.
  static const bool useLocalSampleData = true;

  /// External sample data file path (used when [useLocalSampleData] is true).
  static const String sampleCatalogAssetPath = 'assets/data/catalog.json';

  /// Live REST API configuration (used when [useLocalSampleData] is false).
  static const String baseUrl = 'https://api.trustcart.store/v1';
  static const String catalogEndpoint = '/catalog';
}
