import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wecafe/core/config/env.dart';

/// Initializes the global [Supabase] singleton using `--dart-define` values.
Future<void> initSupabase() async {
  if (!Env.isConfigured) {
    throw StateError(
      'SUPABASE_URL dan SUPABASE_ANON_KEY belum dikonfigurasi melalui --dart-define.',
    );
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );
}

/// Provides the initialized [SupabaseClient] singleton across the app.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
