import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cafe_table_model.dart';
import '../models/menu_item.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';

class CafeRepository {
  CafeRepository(this._client);

  final SupabaseClient _client;

  static const _menuColumns =
      'id, name, category, price, image_url, is_available';
  static const _tableColumns = 'id, table_number, status, created_at';
  static const _orderColumns =
      'id, table_id, total_price, status, created_at, user_id, '
      'tables(table_number), '
      'order_items(id, menu_id, quantity, notes, is_kitchen_done, '
      'menus(name, price))';
  static const _orderHistoryColumns = _orderColumns;

  Future<List<MenuItem>> fetchAvailableMenus() async {
    final rows = await _client
        .from('menus')
        .select(_menuColumns)
        .eq('is_available', true)
        .order('category')
        .order('name');

    return rows
        .map((row) => MenuItem.fromMap(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<CafeTableModel>> getTables() async {
    final rows = await _client
        .from('tables')
        .select(_tableColumns)
        .order('table_number');
    return rows
        .map((row) => CafeTableModel.fromMap(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Stream<List<CafeTableModel>> watchTables() {
    return _client
        .from('tables')
        .stream(primaryKey: const ['id'])
        .order('table_number')
        .map(
          (rows) => rows.map(CafeTableModel.fromMap).toList(growable: false),
        );
  }

  Future<void> updateTableStatus({
    required int tableId,
    required CafeTableStatus status,
  }) async {
    if (tableId <= 0) {
      throw ArgumentError.value(tableId, 'tableId', 'Must be greater than 0.');
    }

    final updated = await _client
        .from('tables')
        .update({'status': status.name})
        .eq('id', tableId)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('Table $tableId could not be updated.');
    }
  }

  Future<OrderModel> fetchOrder(String orderId) async {
    final row = await _client
        .from('orders')
        .select(_orderColumns)
        .eq('id', orderId)
        .maybeSingle();
    if (row == null) {
      throw StateError('Order $orderId was not found.');
    }
    return OrderModel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<CustomerOrderHistoryEntry>> fetchCustomerOrderHistory({
    required String userId,
  }) async {
    _requireCurrentUser(userId);

    final rows = await _client
        .from('orders')
        .select(_orderHistoryColumns)
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return rows
        .map(
          (row) =>
              CustomerOrderHistoryEntry.fromMap(Map<String, dynamic>.from(row)),
        )
        .toList(growable: false);
  }

  Stream<List<CustomerOrderHistoryEntry>> watchCustomerOrderHistory({
    required String userId,
  }) {
    _requireCurrentUser(userId);
    final orderChanges = _client
        .from('orders')
        .stream(primaryKey: const ['id'])
        .eq('user_id', userId);
    final itemChanges = _client
        .from('order_items')
        .stream(primaryKey: const ['id']);

    return _watchOrderRows(
      changes: [orderChanges, itemChanges],
      load: () => fetchCustomerOrderHistory(userId: userId),
    );
  }

  Future<List<StaffOrderEntry>> fetchStaffOrders({
    required String userId,
  }) async {
    _requireCurrentUser(userId);
    final rows = await _client
        .from('orders')
        .select(_orderColumns)
        .order('created_at', ascending: false);

    return rows
        .map((row) => StaffOrderEntry.fromMap(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Stream<List<StaffOrderEntry>> watchStaffOrders({required String userId}) {
    _requireCurrentUser(userId);
    final orderChanges = _client
        .from('orders')
        .stream(primaryKey: const ['id']);
    final itemChanges = _client
        .from('order_items')
        .stream(primaryKey: const ['id']);

    return _watchOrderRows(
      changes: [orderChanges, itemChanges],
      load: () => fetchStaffOrders(userId: userId),
    );
  }

  Stream<OrderModel> watchOrder(String orderId) {
    return _client
        .from('orders')
        .stream(primaryKey: const ['id'])
        .eq('id', orderId)
        .asyncMap((_) => fetchOrder(orderId));
  }

  Future<void> setOrderPaid({
    required String orderId,
    required bool isPaid,
  }) async {
    final updated = await _client
        .from('orders')
        .update({'status': isPaid ? 'paid' : 'pending'})
        .eq('id', orderId)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('Order $orderId could not be updated.');
    }
  }

  Future<void> setKitchenItemDone({
    required String orderId,
    required String itemId,
    required bool isDone,
  }) async {
    final updated = await _client
        .from('order_items')
        .update({'is_kitchen_done': isDone})
        .eq('order_id', orderId)
        .eq('id', itemId)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('Order item $itemId could not be updated.');
    }
  }

  Future<void> completeKitchenOrder(String orderId) async {
    final updatedItems = await _client
        .from('order_items')
        .update({'is_kitchen_done': true})
        .eq('order_id', orderId)
        .select('id');
    if (updatedItems.isEmpty) {
      throw StateError('Order $orderId has no items to complete.');
    }

    final updatedOrder = await _client
        .from('orders')
        .update({'status': 'served'})
        .eq('id', orderId)
        .select('id')
        .maybeSingle();
    if (updatedOrder == null) {
      throw StateError('Order $orderId could not be marked complete.');
    }
  }

  Future<int> fetchAvailableTableId({required int tableNumber}) async {
    if (tableNumber <= 0) {
      throw ArgumentError.value(
        tableNumber,
        'tableNumber',
        'Must be greater than 0.',
      );
    }

    final row = await _client
        .from('tables')
        .select('id')
        .eq('table_number', tableNumber)
        .eq('status', 'available')
        .maybeSingle();
    final id = row?['id'];
    if (id is! num || id <= 0) {
      throw TableUnavailableException(tableNumber);
    }
    return id.toInt();
  }

  Future<OrderModel> placeOrder({
    required int tableId,
    required int totalPrice,
    required List<OrderLineDraft> items,
  }) async {
    if (_client.auth.currentUser == null) {
      throw StateError('Sign in before placing an order.');
    }
    if (tableId <= 0) {
      throw ArgumentError.value(tableId, 'tableId', 'Must be greater than 0.');
    }
    if (totalPrice <= 0) {
      throw ArgumentError.value(
        totalPrice,
        'totalPrice',
        'Must be greater than 0.',
      );
    }
    if (items.isEmpty) {
      throw ArgumentError.value(
        items,
        'items',
        'An order needs at least one item.',
      );
    }
    for (final item in items) {
      if (item.menuId.isEmpty || item.quantity <= 0) {
        throw ArgumentError.value(
          item,
          'items',
          'Every order item needs a menu ID and positive quantity.',
        );
      }
    }

    final orderId = await _client.rpc(
      'create_table_order',
      params: {
        'p_table_id': tableId,
        'p_total_price': totalPrice,
        'p_items': items
            .map(
              (item) => {
                'menu_id': item.menuId,
                'quantity': item.quantity,
                'notes': item.notes.trim().isEmpty ? null : item.notes.trim(),
              },
            )
            .toList(growable: false),
      },
    );
    if (orderId is! String || orderId.isEmpty) {
      throw StateError('Supabase returned an invalid order ID.');
    }

    try {
      return await fetchOrder(orderId);
    } catch (error) {
      throw OrderRefreshException(orderId, error);
    }
  }

  void _requireCurrentUser(String userId) {
    if (userId.isEmpty || _client.auth.currentUser?.id != userId) {
      throw StateError('Orders can only be accessed for the signed-in user.');
    }
  }

  Stream<List<T>> _watchOrderRows<T>({
    required List<Stream<List<Map<String, dynamic>>>> changes,
    required Future<List<T>> Function() load,
  }) {
    return Stream<List<T>>.multi((controller) {
      final subscriptions = <StreamSubscription<List<Map<String, dynamic>>>>[];
      var isCancelled = false;
      var isRefreshing = false;
      var refreshQueued = false;
      var refreshScheduled = false;
      var completedSources = 0;

      Future<void> refresh() async {
        if (isCancelled) return;
        if (isRefreshing) {
          refreshQueued = true;
          return;
        }

        isRefreshing = true;
        do {
          refreshQueued = false;
          try {
            final rows = await load();
            if (!isCancelled) controller.add(rows);
          } catch (error, stackTrace) {
            if (!isCancelled) controller.addError(error, stackTrace);
          }
        } while (refreshQueued && !isCancelled);
        isRefreshing = false;
      }

      void scheduleRefresh(List<Map<String, dynamic>> _) {
        if (refreshScheduled || isCancelled) return;
        refreshScheduled = true;
        scheduleMicrotask(() {
          refreshScheduled = false;
          unawaited(refresh());
        });
      }

      void forwardError(Object error, StackTrace stackTrace) {
        if (!isCancelled) controller.addError(error, stackTrace);
      }

      for (final stream in changes) {
        subscriptions.add(
          stream.listen(
            scheduleRefresh,
            onError: forwardError,
            onDone: () {
              completedSources++;
              if (!isCancelled && completedSources == changes.length) {
                isCancelled = true;
                controller.close();
              }
            },
          ),
        );
      }

      controller.onCancel = () async {
        isCancelled = true;
        await Future.wait(
          subscriptions.map((subscription) => subscription.cancel()),
        );
      };
    });
  }
}

class CustomerOrderHistoryEntry {
  const CustomerOrderHistoryEntry({
    required this.order,
    required this.tableNumber,
  });

  final OrderModel order;
  final int? tableNumber;

  factory CustomerOrderHistoryEntry.fromMap(Map<String, dynamic> row) {
    return CustomerOrderHistoryEntry(
      order: OrderModel.fromMap(row),
      tableNumber: _tableNumberFromRow(row),
    );
  }
}

class StaffOrderEntry {
  const StaffOrderEntry({required this.order, required this.tableNumber});

  final OrderModel order;
  final int? tableNumber;

  factory StaffOrderEntry.fromMap(Map<String, dynamic> row) {
    return StaffOrderEntry(
      order: OrderModel.fromMap(row),
      tableNumber: _tableNumberFromRow(row),
    );
  }
}

int? _tableNumberFromRow(Map<String, dynamic> row) {
  final table = _relatedRow(row['tables']);
  final tableNumber = table?['table_number'];
  if (tableNumber != null && tableNumber is! num) {
    throw const FormatException('Invalid table number in order data.');
  }
  return (tableNumber as num?)?.toInt();
}

Map<String, dynamic>? _relatedRow(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is List && value.isNotEmpty && value.first is Map) {
    return Map<String, dynamic>.from(value.first as Map);
  }
  return null;
}

class OrderRefreshException implements Exception {
  const OrderRefreshException(this.orderId, this.cause);

  final String orderId;
  final Object cause;

  @override
  String toString() =>
      'Order $orderId was created, but could not be loaded: $cause';
}

class TableUnavailableException implements Exception {
  const TableUnavailableException(this.tableNumber);

  final int tableNumber;

  @override
  String toString() => 'Table #$tableNumber is unavailable for ordering.';
}
