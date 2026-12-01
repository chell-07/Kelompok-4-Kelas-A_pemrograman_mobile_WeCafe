import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/app.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/database/supabase_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Env.isConfigured) {
    await initSupabase();
  } else {
    debugPrint(
      '[WeCafe] Peringatan: SUPABASE_URL atau SUPABASE_ANON_KEY belum diberikan '
      'melalui --dart-define. Aplikasi berjalan dalam mode lokal.',
    );
  }

  runApp(
    const ProviderScope(
      child: WeCafeApp(),
    ),
  );
}
