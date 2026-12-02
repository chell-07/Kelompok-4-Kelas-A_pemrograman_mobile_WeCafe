import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/app.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/database/supabase_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env', isOptional: true);

  if (Env.isConfigured) {
    await initSupabase();
  } else {
    debugPrint(
      '[WeCafe] Peringatan: Supabase belum dikonfigurasi. '
      'Aplikasi berjalan dalam mode lokal.',
    );
  }

  runApp(const ProviderScope(child: WeCafeApp()));
}
