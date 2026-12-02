import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cafe_account.dart';
import '../repositories/cafe_auth_repository.dart';
import '../repositories/cafe_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final cafeAuthRepositoryProvider = Provider<CafeAuthRepository>(
  (ref) => CafeAuthRepository(ref.watch(supabaseClientProvider)),
);

final cafeRepositoryProvider = Provider<CafeRepository>(
  (ref) => CafeRepository(ref.watch(supabaseClientProvider)),
);

final authStateProvider = StreamProvider<CafeAccount?>(
  (ref) => ref.watch(cafeAuthRepositoryProvider).authStateChanges,
);
