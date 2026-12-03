import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cafe_account.dart';
import '../models/cafe_table_model.dart';
import '../models/menu_item.dart';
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

final availableMenusProvider = FutureProvider.autoDispose<List<MenuItem>>(
  (ref) => ref.watch(cafeRepositoryProvider).fetchAvailableMenus(),
);

final cafeTablesProvider = StreamProvider.autoDispose<List<CafeTableModel>>(
  (ref) => ref.watch(cafeRepositoryProvider).watchTables(),
);

final staffOrdersProvider = StreamProvider.autoDispose
    .family<List<StaffOrderEntry>, String>(
      (ref, userId) =>
          ref.watch(cafeRepositoryProvider).watchStaffOrders(userId: userId),
    );

final customerOrderHistoryProvider = StreamProvider.autoDispose
    .family<List<CustomerOrderHistoryEntry>, String>(
      (ref, userId) => ref
          .watch(cafeRepositoryProvider)
          .watchCustomerOrderHistory(userId: userId),
    );

final authStateProvider = StreamProvider<CafeAccount?>(
  (ref) => ref.watch(cafeAuthRepositoryProvider).authStateChanges,
);
