import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration loaded from gitignored `.env` (or `--dart-define`).
///
/// Only public client credentials (`SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`)
/// are ever loaded into the mobile app; secret/service keys must stay server-side.
abstract final class EnvConfig {
  static const String _defineUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _definePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static String get supabaseUrl {
    if (_defineUrl.isNotEmpty) return _normalizeUrl(_defineUrl);
    final raw = dotenv.maybeGet('SUPABASE_URL') ?? '';
    return _normalizeUrl(raw);
  }

  static String get supabasePublishableKey {
    if (_definePublishableKey.isNotEmpty) return _definePublishableKey;
    return dotenv.maybeGet('SUPABASE_PUBLISHABLE_KEY')?.trim() ?? '';
  }

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  static String _normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/rest/v1/')) {
      return trimmed.substring(0, trimmed.length - '/rest/v1/'.length);
    }
    if (trimmed.endsWith('/rest/v1')) {
      return trimmed.substring(0, trimmed.length - '/rest/v1'.length);
    }
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
