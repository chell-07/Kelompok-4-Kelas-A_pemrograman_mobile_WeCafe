import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/env_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  if (!EnvConfig.isConfigured) {
    throw StateError(
      'Supabase is not configured. Set SUPABASE_URL and '
      'SUPABASE_PUBLISHABLE_KEY in .env or with --dart-define.',
    );
  }

  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    publishableKey: EnvConfig.supabasePublishableKey,
  );
  runApp(const ProviderScope(child: WeCafeApp()));
}
