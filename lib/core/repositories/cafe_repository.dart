import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/menu_item.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';

class CafeRepository {
  CafeRepository(this._client);

  final SupabaseClient _client;

  static const _menuColumns =
      'id, name, category, price, image_url, is_available';
  static const _orderColumns =
      'id, table_id, total_price, status, created_at, '
      'order_items(id, menu_id, quantity, notes, menus(name, price))';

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

  Stream<OrderModel> watchOrder(String orderId) {
    return _client
        .from('orders')
        .stream(primaryKey: const ['id'])
        .eq('id', orderId)
        .asyncMap((_) => fetchOrder(orderId));
  }

  Future<OrderModel> placeOrder({
    required int tableId,
    required List<OrderLineDraft> items,
  }) async {
    if (_client.auth.currentUser == null) {
      throw StateError('Sign in before placing an order.');
    }
    if (tableId <= 0) {
      throw ArgumentError.value(tableId, 'tableId', 'Must be greater than 0.');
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
      'wecafe_place_order',
      params: {
        'p_table_id': tableId,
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
}

class OrderRefreshException implements Exception {
  const OrderRefreshException(this.orderId, this.cause);

  final String orderId;
  final Object cause;

  @override
  String toString() =>
      'Order $orderId was created, but could not be loaded: $cause';
}
