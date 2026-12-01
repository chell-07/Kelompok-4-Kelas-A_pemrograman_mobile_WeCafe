/// Compile-time environment configuration and public WeCafe constants.
abstract final class Env {
  /// Supabase project URL injected via `--dart-define=SUPABASE_URL=...`.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase anonymous/publishable key injected via `--dart-define=SUPABASE_ANON_KEY=...`.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Whether required Supabase credentials have been provided at compile time.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Official cafe display name & location coordinates (Kampus Teknik Unhas, Gowa).
  static const String cafeName = 'WeCafe • Kampus Teknik Unhas';
  static const double cafeLatitude = -5.2308;
  static const double cafeLongitude = 119.5023;

  /// Public Google Maps link for WeCafe (Kampus Teknik Unhas, Gowa).
  static const String googleMapsUrl =
      'https://maps.google.com/?q=-5.2308,119.5023';

  /// Public Google Review link for WeCafe.
  static const String googleReviewUrl =
      'https://search.google.com/local/writereview?placeid=ChIJxWv9B--aZS4RMHwX3z7v8w';
}
