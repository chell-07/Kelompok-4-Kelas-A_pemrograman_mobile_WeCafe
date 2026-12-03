import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/core/advance_dart.dart';
import 'package:wecafe/core/models/cafe_table_model.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/order_model.dart';
import 'package:wecafe/core/repositories/cafe_repository.dart';

void main() {
  group('CafeTableModel', () {
    test('parses persisted table status and timestamps', () {
      final table = CafeTableModel.fromMap({
        'id': 4,
        'table_number': 12,
        'status': 'available',
        'created_at': '2026-12-04T00:00:00Z',
      });

      expect(table.id, 4);
      expect(table.tableNumber, 12);
      expect(table.status, CafeTableStatus.available);
      expect(table.createdAt, DateTime.parse('2026-12-04T00:00:00Z'));
    });

    test('rejects unknown table statuses', () {
      expect(
        () => CafeTableModel.fromMap({
          'id': 4,
          'table_number': 12,
          'status': 'reserved',
          'created_at': '2026-12-04T00:00:00Z',
        }),
        throwsFormatException,
      );
    });
  });

  group('MenuItem', () {
    test('parses the existing Supabase menu columns', () {
      final menu = MenuItem.fromMap({
        'id': 'menu-1',
        'name': 'Cafe Latte',
        'category': 'Coffee',
        'price': 24000,
        'image_url': null,
        'is_available': true,
      });

      expect(menu.id, 'menu-1');
      expect(menu.price, 24000);
      expect(menu.imageUrl, isNull);
      expect(menu.isAvailable, isTrue);
    });

    test('rejects rows missing required menu data', () {
      expect(
        () => MenuItem.fromMap({'id': 'menu-1', 'name': 'Cafe Latte'}),
        throwsFormatException,
      );
    });
  });

  test('parses nested order items, notes, and all persisted order fields', () {
    final order = OrderModel.fromMap({
      'id': 'order-1',
      'table_id': 3,
      'total_price': 48000,
      'status': 'preparing',
      'created_at': '2026-12-01T10:00:00Z',
      'order_items': [
        {
          'id': 'item-1',
          'menu_id': 'menu-1',
          'quantity': 2,
          'notes': 'Less ice',
          'menus': {'name': 'Cafe Latte', 'price': 24000},
        },
      ],
    });

    expect(order.status, OrderStatus.preparing);
    expect(order.tableId, 3);
    expect(order.items.single.menuName, 'Cafe Latte');
    expect(order.items.single.quantity, 2);
    expect(order.items.single.notes, 'Less ice');
  });

  test('rejects unknown persisted order statuses', () {
    expect(
      () => OrderModel.fromMap({
        'id': 'order-1',
        'table_id': 3,
        'total_price': 0,
        'status': 'unknown',
        'created_at': '2026-12-01T10:00:00Z',
        'order_items': [],
      }),
      throwsFormatException,
    );
  });

  test('maps customer history rows with table and item relations', () {
    final entry = CustomerOrderHistoryEntry.fromMap({
      'id': 'order-1',
      'table_id': 3,
      'total_price': 48000,
      'status': 'pending',
      'created_at': '2026-12-01T10:00:00Z',
      'user_id': 'customer-1',
      'tables': {'table_number': 23},
      'order_items': [
        {
          'id': 'item-1',
          'menu_id': 'menu-1',
          'quantity': 2,
          'notes': null,
          'menus': {'name': 'Cafe Latte', 'price': 24000},
        },
      ],
    });

    expect(entry.order.userId, 'customer-1');
    expect(entry.tableNumber, 23);
    expect(entry.order.items.single.menuName, 'Cafe Latte');
  });

  test('maps staff order rows with payment and kitchen relations', () {
    final entry = StaffOrderEntry.fromMap({
      'id': 'order-2',
      'table_id': 3,
      'total_price': 24000,
      'status': 'preparing',
      'created_at': '2026-12-01T10:00:00Z',
      'tables': {'table_number': 23},
      'order_items': [
        {
          'id': 'item-2',
          'menu_id': 'menu-1',
          'quantity': 1,
          'notes': null,
          'is_kitchen_done': true,
          'menus': {'name': 'Cafe Latte', 'price': 24000},
        },
      ],
    });

    expect(entry.tableNumber, 23);
    expect(entry.order.isPaid, isTrue);
    expect(entry.order.kitchenCompleted, isFalse);
    expect(entry.order.items.single.isKitchenDone, isTrue);
    expect(entry.order.items.single.menu?.name, 'Cafe Latte');
  });

  test('paid status is paid but not yet kitchen-completed', () {
    final order = OrderModel.fromMap({
      'id': 'order-paid',
      'table_id': 3,
      'total_price': 24000,
      'status': 'paid',
      'created_at': '2026-12-04T00:00:00Z',
      'order_items': [
        {
          'id': 'item-paid',
          'menu_id': 'menu-1',
          'quantity': 1,
          'is_kitchen_done': false,
        },
      ],
    });

    expect(order.isPaid, isTrue);
    expect(order.kitchenCompleted, isFalse);
    expect(order.isInKitchenQueue, isTrue);
  });

  test('maps persisted users roles to app destinations', () {
    expect(UserRole.fromRaw('admin'), UserRole.admin);
    expect(UserRole.fromRaw('customer'), UserRole.customer);
    expect(UserRole.fromRaw('kasir'), UserRole.cashier);
    expect(UserRole.fromRaw('kitchen'), UserRole.kitchen);
    expect(() => UserRole.fromRaw('cashier'), throwsFormatException);
    expect(() => UserRole.fromRaw('staff'), throwsFormatException);
  });
}
