/// Supabase REST API configuration for Thirumani IT Solutions.
/// Supports compile-time overrides via `--dart-define=SUPABASE_URL=...`
/// and `--dart-define=SUPABASE_API_KEY=...` for CI/CD secret injection.
class SupabaseConfig {
  static const String restBaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://yheckfsxhcdnwoaraqoi.supabase.co/rest/v1',
  );

  static const String apiKey = String.fromEnvironment(
    'SUPABASE_API_KEY',
    defaultValue: 'sb_publishable_-TWigfdORuHSL3MQ8kIUKg_UJf7j0fo',
  );

  static const Duration requestTimeout = Duration(seconds: 12);
}
