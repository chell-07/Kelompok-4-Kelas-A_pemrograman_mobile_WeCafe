import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/core/advance_dart.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/order_model.dart';

void main() {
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

  test('maps persisted users roles to app destinations', () {
    expect(UserRole.fromRaw('admin'), UserRole.admin);
    expect(UserRole.fromRaw('customer'), UserRole.customer);
    expect(() => UserRole.fromRaw('staff'), throwsFormatException);
  });
}
