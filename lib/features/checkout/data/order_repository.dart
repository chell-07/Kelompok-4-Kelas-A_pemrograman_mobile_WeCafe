import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/database/local_db.dart';
import 'package:wecafe/core/database/supabase_provider.dart';
import 'package:wecafe/core/models/cart_item.dart';
import 'package:wecafe/core/models/order_item_model.dart';
import 'package:wecafe/core/models/order_model.dart';
import 'package:wecafe/core/models/order_status.dart';

/// Result returned when submitting a checkout order.
@immutable
class OrderCheckoutResult {
  const OrderCheckoutResult({
    required this.order,
    required this.isQueuedOffline,
  });

  final OrderModel order;
  final bool isQueuedOffline;
}

/// Domain exception thrown by [OrderRepository] on validation or fatal errors.
class OrderRepositoryException implements Exception {
  const OrderRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Offline queue abstraction for saving unsubmitted checkout requests to Drift.
abstract interface class PendingOrderQueueDataSource {
  Future<int> enqueuePendingOrder({
    required int tableId,
    required String itemsJson,
    String? userId,
    String paymentMethod = 'Qris',
  });
}

/// Drift-backed [PendingOrderQueueDataSource] writing into `pending_orders`.
class DriftPendingOrderQueueDataSource implements PendingOrderQueueDataSource {
  DriftPendingOrderQueueDataSource(this._localDb);

  final AppDatabase _localDb;

  @override
  Future<int> enqueuePendingOrder({
    required int tableId,
    required String itemsJson,
    String? userId,
    String paymentMethod = 'Qris',
  }) {
    return _localDb.enqueuePendingOrder(
      tableId: tableId,
      itemsJson: itemsJson,
      userId: userId,
      paymentMethod: paymentMethod,
    );
  }
}

/// Contract for Customer checkout, live order tracking, and order history.
abstract interface class OrderRepository {
  Future<OrderCheckoutResult> createOrder({
    required int tableId,
    required List<CartItem> items,
    required String paymentMethod,
    String? userId,
    String? qrisPayload,
  });

  Stream<OrderModel?> watchOrder(String orderId);

  Future<OrderModel?> fetchOrderById(String orderId);

  Future<List<OrderModel>> fetchOrderHistory({
    String? userId,
    int? tableId,
  });
}

List<Map<String, dynamic>> _buildOrderItemsPayload(List<CartItem> items) {
  return items.map((item) {
    final trimmedNotes = item.notes?.trim();
    return <String, dynamic>{
      'menu_id': item.menu.id,
      'quantity': item.quantity,
      if (trimmedNotes != null && trimmedNotes.isNotEmpty)
        'notes': trimmedNotes,
    };
  }).toList();
}

OrderModel _buildSyntheticOrder({
  required String orderId,
  required int tableId,
  required List<CartItem> items,
  required String paymentMethod,
  String? userId,
}) {
  final totalPrice = items.fold<int>(0, (sum, item) => sum + item.subtotal);
  final now = DateTime.now();
  return OrderModel(
    id: orderId,
    tableId: tableId,
    totalPrice: totalPrice,
    status: OrderStatus.pending,
    createdAt: now,
    userId: userId,
    paymentMethod: paymentMethod,
    isPaid: false,
    kitchenCompleted: false,
    items: List<OrderItemModel>.generate(items.length, (index) {
      final cartItem = items[index];
      return OrderItemModel(
        id: '$orderId-item-$index',
        orderId: orderId,
        menuId: cartItem.menu.id,
        quantity: cartItem.quantity,
        notes: cartItem.notes,
        isKitchenDone: false,
        menu: OrderMenuSnippet(
          name: cartItem.menu.name,
          price: cartItem.menu.price,
        ),
      );
    }),
  );
}

/// Supabase-backed [OrderRepository] calling `create_order_with_items` RPC
/// with automatic Drift offline fallback and Realtime `orders` streaming.
class SupabaseOrderRepository implements OrderRepository {
  SupabaseOrderRepository({
    required this._client,
    required this._offlineQueue,
  });

  final SupabaseClient _client;
  final PendingOrderQueueDataSource _offlineQueue;
  final Map<String, OrderModel> _localQueuedOrders = <String, OrderModel>{};

  @override
  Future<OrderCheckoutResult> createOrder({
    required int tableId,
    required List<CartItem> items,
    required String paymentMethod,
    String? userId,
    String? qrisPayload,
  }) async {
    if (tableId <= 0) {
      throw const OrderRepositoryException('Nomor meja tidak valid.');
    }
    if (items.isEmpty) {
      throw const OrderRepositoryException('Keranjang pesanan masih kosong.');
    }

    final payloadItems = _buildOrderItemsPayload(items);
    final effectiveUserId = userId ?? _client.auth.currentUser?.id;

    try {
      dynamic rpcResponse;
      try {
        rpcResponse = await _client.rpc(
          'create_order_with_items',
          params: <String, dynamic>{
            'p_table_id': tableId,
            'p_user_id': effectiveUserId,
            'p_payment_method': paymentMethod,
            'p_items': payloadItems,
            if (qrisPayload != null && qrisPayload.isNotEmpty)
              'p_qris_payload': qrisPayload,
          },
        );
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST202' && qrisPayload != null) {
          // Backward compatibility when SQL RPC does not yet accept p_qris_payload.
          rpcResponse = await _client.rpc(
            'create_order_with_items',
            params: <String, dynamic>{
              'p_table_id': tableId,
              'p_user_id': effectiveUserId,
              'p_payment_method': paymentMethod,
              'p_items': payloadItems,
            },
          );
        } else {
          rethrow;
        }
      }

      if (rpcResponse is! Map) {
        throw const OrderRepositoryException(
          'Respons server tidak valid saat membuat pesanan.',
        );
      }

      final createdOrder = OrderModel.fromJson(
        Map<String, dynamic>.from(rpcResponse),
      );
      final hydrated = await fetchOrderById(createdOrder.id);
      if (hydrated != null && hydrated.items.isNotEmpty) {
        return OrderCheckoutResult(order: hydrated, isQueuedOffline: false);
      }

      final fallbackOrder = createdOrder.copyWith(
        items: _buildSyntheticOrder(
          orderId: createdOrder.id,
          tableId: tableId,
          items: items,
          paymentMethod: paymentMethod,
          userId: effectiveUserId,
        ).items,
      );
      return OrderCheckoutResult(order: fallbackOrder, isQueuedOffline: false);
    } on OrderRepositoryException {
      rethrow;
    } catch (_) {
      final localId = await _offlineQueue.enqueuePendingOrder(
        tableId: tableId,
        itemsJson: jsonEncode(payloadItems),
        userId: effectiveUserId,
        paymentMethod: paymentMethod,
      );
      final localOrder = _buildSyntheticOrder(
        orderId: 'local-$localId',
        tableId: tableId,
        items: items,
        paymentMethod: paymentMethod,
        userId: effectiveUserId,
      );
      _localQueuedOrders[localOrder.id] = localOrder;
      return OrderCheckoutResult(order: localOrder, isQueuedOffline: true);
    }
  }

  @override
  Future<OrderModel?> fetchOrderById(String orderId) async {
    final localOrder = _localQueuedOrders[orderId];
    if (localOrder != null) {
      return localOrder;
    }

    final row = await _client
        .from('orders')
        .select('*, order_items(*, menus(name, price))')
        .eq('id', orderId)
        .maybeSingle();

    if (row == null) {
      return null;
    }
    return OrderModel.fromJson(Map<String, dynamic>.from(row));
  }

  @override
  Stream<OrderModel?> watchOrder(String orderId) async* {
    final localOrder = _localQueuedOrders[orderId];
    if (localOrder != null) {
      yield localOrder;
      return;
    }

    yield await fetchOrderById(orderId);

    await for (final rows
        in _client
            .from('orders')
            .stream(primaryKey: ['id'])
            .eq('id', orderId)) {
      if (rows.isEmpty) {
        yield null;
      } else {
        yield await fetchOrderById(orderId);
      }
    }
  }

  @override
  Future<List<OrderModel>> fetchOrderHistory({
    String? userId,
    int? tableId,
  }) async {
    var query = _client
        .from('orders')
        .select('*, order_items(*, menus(name, price))');

    final effectiveUserId = userId ?? _client.auth.currentUser?.id;
    if (effectiveUserId != null && effectiveUserId.isNotEmpty) {
      query = query.eq('user_id', effectiveUserId);
    } else if (tableId != null && tableId > 0) {
      query = query.eq('table_id', tableId);
    }

    final rows = await query.order('created_at', ascending: false);
    final remoteOrders = rows
        .map((row) => OrderModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();

    final matchingLocal = _localQueuedOrders.values.where((order) {
      if (tableId != null && tableId > 0) {
        return order.tableId == tableId;
      }
      return true;
    }).toList();

    return <OrderModel>[...matchingLocal.reversed, ...remoteOrders];
  }
}

/// In-memory [OrderRepository] for local demo mode and unit/widget tests.
class FakeOrderRepository implements OrderRepository {
  FakeOrderRepository({
    this._offlineQueue,
    List<OrderModel>? initialOrders,
    this.simulateOffline = false,
  }) : _orders = List<OrderModel>.from(initialOrders ?? _defaultSampleOrders());

  final PendingOrderQueueDataSource? _offlineQueue;
  final List<OrderModel> _orders;
  bool simulateOffline;
  int _counter = 1;
  final StreamController<OrderModel> _controller =
      StreamController<OrderModel>.broadcast();

  static List<OrderModel> _defaultSampleOrders() {
    final now = DateTime.now();
    return <OrderModel>[
      OrderModel(
        id: 'ord-23qris01',
        tableId: 23,
        totalPrice: 105000,
        status: OrderStatus.preparing,
        createdAt: now.subtract(const Duration(minutes: 15)),
        paymentMethod: 'Qris',
        isPaid: true,
        paidAt: now.subtract(const Duration(minutes: 14)),
        kitchenCompleted: false,
        items: const <OrderItemModel>[
          OrderItemModel(
            id: 'oi-sample-1',
            orderId: 'ord-23qris01',
            menuId: 'sn-1',
            quantity: 1,
            notes: 'Less spicy',
            isKitchenDone: true,
            menu: OrderMenuSnippet(name: 'Beef Arabic Kebab', price: 40000),
          ),
          OrderItemModel(
            id: 'oi-sample-2',
            orderId: 'ord-23qris01',
            menuId: 'dr-1',
            quantity: 1,
            notes: 'Less ice',
            isKitchenDone: false,
            menu: OrderMenuSnippet(name: 'Authentic Matcha', price: 30000),
          ),
          OrderItemModel(
            id: 'oi-sample-3',
            orderId: 'ord-23qris01',
            menuId: 'sn-2',
            quantity: 1,
            isKitchenDone: false,
            menu: OrderMenuSnippet(name: 'Beef Taco', price: 35000),
          ),
        ],
      ),
      OrderModel(
        id: 'ord-23cash02',
        tableId: 23,
        totalPrice: 70000,
        status: OrderStatus.paid,
        createdAt: now.subtract(const Duration(hours: 2)),
        paymentMethod: 'Cash',
        isPaid: true,
        paidAt: now.subtract(const Duration(hours: 1, minutes: 58)),
        kitchenCompleted: true,
        items: const <OrderItemModel>[
          OrderItemModel(
            id: 'oi-sample-4',
            orderId: 'ord-23cash02',
            menuId: 'mc-3',
            quantity: 1,
            isKitchenDone: true,
            menu: OrderMenuSnippet(name: 'Jakarta Fried Rice', price: 40000),
          ),
          OrderItemModel(
            id: 'oi-sample-5',
            orderId: 'ord-23cash02',
            menuId: 'dr-2',
            quantity: 1,
            isKitchenDone: true,
            menu: OrderMenuSnippet(name: 'Thai Tea', price: 30000),
          ),
        ],
      ),
    ];
  }

  @override
  Future<OrderCheckoutResult> createOrder({
    required int tableId,
    required List<CartItem> items,
    required String paymentMethod,
    String? userId,
    String? qrisPayload,
  }) async {
    if (tableId <= 0) {
      throw const OrderRepositoryException('Nomor meja tidak valid.');
    }
    if (items.isEmpty) {
      throw const OrderRepositoryException('Keranjang pesanan masih kosong.');
    }

    if (simulateOffline) {
      final queue = _offlineQueue;
      final localId = queue != null
          ? await queue.enqueuePendingOrder(
              tableId: tableId,
              itemsJson: jsonEncode(_buildOrderItemsPayload(items)),
              userId: userId,
              paymentMethod: paymentMethod,
            )
          : _counter++;

      final offlineOrder = _buildSyntheticOrder(
        orderId: 'local-$localId',
        tableId: tableId,
        items: items,
        paymentMethod: paymentMethod,
        userId: userId,
      );
      _orders.insert(0, offlineOrder);
      _controller.add(offlineOrder);
      return OrderCheckoutResult(order: offlineOrder, isQueuedOffline: true);
    }

    final seq = _counter++;
    final orderId = 'ord-${tableId.toString().padLeft(2, '0')}-$seq';
    final created = _buildSyntheticOrder(
      orderId: orderId,
      tableId: tableId,
      items: items,
      paymentMethod: paymentMethod,
      userId: userId,
    );
    _orders.insert(0, created);
    _controller.add(created);
    return OrderCheckoutResult(order: created, isQueuedOffline: false);
  }

  @override
  Future<OrderModel?> fetchOrderById(String orderId) async {
    for (final order in _orders) {
      if (order.id == orderId) {
        return order;
      }
    }
    return null;
  }

  @override
  Stream<OrderModel?> watchOrder(String orderId) async* {
    yield await fetchOrderById(orderId);
    yield* _controller.stream.where((order) => order.id == orderId);
  }

  @override
  Future<List<OrderModel>> fetchOrderHistory({
    String? userId,
    int? tableId,
  }) async {
    return _orders.where((order) {
      if (userId != null && userId.isNotEmpty && order.userId != userId) {
        return false;
      }
      if (tableId != null && tableId > 0 && order.tableId != tableId) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Pushes a live order state update (e.g. Cashier DONE / Kitchen FINISH).
  void simulateOrderUpdate(OrderModel updated) {
    final index = _orders.indexWhere((order) => order.id == updated.id);
    if (index == -1) {
      _orders.insert(0, updated);
    } else {
      _orders[index] = updated;
    }
    _controller.add(updated);
  }

  void dispose() {
    _controller.close();
  }
}

/// Provides the Drift-backed [PendingOrderQueueDataSource].
final pendingOrderQueueProvider = Provider<PendingOrderQueueDataSource>((ref) {
  return DriftPendingOrderQueueDataSource(ref.watch(localDbProvider));
});

/// Provides the active [OrderRepository] implementation.
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final offlineQueue = ref.watch(pendingOrderQueueProvider);

  if (!Env.isConfigured) {
    final fake = FakeOrderRepository(offlineQueue: offlineQueue);
    ref.onDispose(fake.dispose);
    return fake;
  }

  return SupabaseOrderRepository(
    client: ref.watch(supabaseClientProvider),
    offlineQueue: offlineQueue,
  );
});
