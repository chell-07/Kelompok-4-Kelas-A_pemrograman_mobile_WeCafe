import 'package:supabase_flutter/supabase_flutter.dart';

import '../env_config.dart';

Future<void> initSupabase() async {
  if (!EnvConfig.isConfigured) {
    throw StateError('Supabase URL and publishable key must be configured.');
  }

  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    publishableKey: EnvConfig.supabasePublishableKey,
  );
}
