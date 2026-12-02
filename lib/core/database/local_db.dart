import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'local_db.g.dart';

/// Canonical action types stored in `pending_status_updates` for offline replay
/// by Member 3's `SyncManager`.
abstract final class PendingStatusAction {
  static const String toggleKitchenItemDone = 'toggle_kitchen_item_done';
  static const String completeKitchenOrder = 'complete_kitchen_order';
  static const String confirmOrderPayment = 'confirm_order_payment';
}

/// Drift table storing offline-cached catalog menus from `public.menus`.
@DataClassName('CachedMenuRow')
class CachedMenus extends Table {
  @override
  String get tableName => 'cached_menus';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  IntColumn get price => integer()();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Drift table storing offline checkout requests for Member 3's `SyncManager`.
@DataClassName('PendingOrderRow')
class PendingOrders extends Table {
  @override
  String get tableName => 'pending_orders';

  IntColumn get localId => integer().autoIncrement()();
  IntColumn get tableId => integer()();
  TextColumn get userId => text().nullable()();
  TextColumn get paymentMethod =>
      text().withDefault(const Constant('Qris'))();
  TextColumn get itemsJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
}

/// Drift table storing offline kitchen/cashier status mutations to be replayed
/// when network connectivity returns.
@DataClassName('PendingStatusUpdateRow')
class PendingStatusUpdates extends Table {
  @override
  String get tableName => 'pending_status_updates';

  IntColumn get localId => integer().autoIncrement()();
  TextColumn get actionType => text()();
  TextColumn get targetId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
}

/// Local SQLite database backed by Drift for offline menu cache & sync queues.
@DriftDatabase(tables: [CachedMenus, PendingOrders, PendingStatusUpdates])
class AppDatabase extends _$AppDatabase {
  /// Creates the production file-backed database.
  AppDatabase() : super(_openConnection());

  /// Creates an isolated database instance (for example, in-memory for tests).
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  // --------------------------------------------------------------------------
  // 1. Cached Menus
  // --------------------------------------------------------------------------

  /// Returns all locally cached menus marked as available, sorted cleanly.
  Future<List<CachedMenuRow>> getAvailableCachedMenus() {
    return (select(cachedMenus)
          ..where((tbl) => tbl.isAvailable.equals(true))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.category),
            (tbl) => OrderingTerm.asc(tbl.name),
          ]))
        .get();
  }

  /// Replaces the cached menu snapshot atomically inside a transaction.
  Future<void> replaceCachedMenus(List<CachedMenusCompanion> entries) {
    return transaction(() async {
      await delete(cachedMenus).go();
      if (entries.isNotEmpty) {
        await batch((batch) {
          batch.insertAll(cachedMenus, entries);
        });
      }
    });
  }

  /// Clears all rows from `cached_menus`.
  Future<void> clearCachedMenus() {
    return delete(cachedMenus).go();
  }

  // --------------------------------------------------------------------------
  // 2. Pending Orders (Member 3 Checkout Offline Queue)
  // --------------------------------------------------------------------------

  /// Enqueues an offline checkout payload to be replayed by `SyncManager`.
  Future<int> enqueuePendingOrder({
    required int tableId,
    required String itemsJson,
    String? userId,
    String paymentMethod = 'Qris',
  }) {
    return into(pendingOrders).insert(
      PendingOrdersCompanion.insert(
        tableId: tableId,
        userId: Value(userId),
        paymentMethod: Value(paymentMethod),
        itemsJson: itemsJson,
      ),
    );
  }

  /// Returns queued offline orders ordered oldest-first.
  Future<List<PendingOrderRow>> getPendingOrders() {
    return (select(pendingOrders)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.createdAt)]))
        .get();
  }

  /// Removes a queued order once it has been synced to Supabase.
  Future<int> deletePendingOrder(int localId) {
    return (delete(pendingOrders)
          ..where((tbl) => tbl.localId.equals(localId)))
        .go();
  }

  /// Increments the retry counter after a failed order sync attempt.
  Future<void> incrementPendingOrderRetry(int localId) {
    return (update(pendingOrders)
          ..where((tbl) => tbl.localId.equals(localId)))
        .write(
      PendingOrdersCompanion.custom(
        retryCount: pendingOrders.retryCount + const Constant(1),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // 3. Pending Status Updates (Kitchen Mode & Cashier Mode Offline Queue)
  // --------------------------------------------------------------------------

  /// Enqueues an offline status mutation (e.g. `toggle_kitchen_item_done`,
  /// `complete_kitchen_order`, or `confirm_order_payment`).
  Future<int> enqueuePendingStatusUpdate({
    required String actionType,
    required String targetId,
    required String payloadJson,
  }) {
    return into(pendingStatusUpdates).insert(
      PendingStatusUpdatesCompanion.insert(
        actionType: actionType,
        targetId: targetId,
        payloadJson: payloadJson,
      ),
    );
  }

  /// Returns queued offline status mutations ordered oldest-first.
  Future<List<PendingStatusUpdateRow>> getPendingStatusUpdates() {
    return (select(pendingStatusUpdates)
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.createdAt),
            (tbl) => OrderingTerm.asc(tbl.localId),
          ]))
        .get();
  }

  /// Removes a queued status update after it has been successfully replayed.
  Future<int> deletePendingStatusUpdate(int localId) {
    return (delete(pendingStatusUpdates)
          ..where((tbl) => tbl.localId.equals(localId)))
        .go();
  }

  /// Increments the retry counter after a failed status replay attempt.
  Future<void> incrementPendingStatusUpdateRetry(int localId) {
    return (update(pendingStatusUpdates)
          ..where((tbl) => tbl.localId.equals(localId)))
        .write(
      PendingStatusUpdatesCompanion.custom(
        retryCount: pendingStatusUpdates.retryCount + const Constant(1),
      ),
    );
  }

  /// Clears all queued offline status updates.
  Future<int> clearPendingStatusUpdates() {
    return delete(pendingStatusUpdates).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'wecafe_local.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

/// Provides the application-wide [AppDatabase] singleton.
final localDbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
