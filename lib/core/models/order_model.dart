import '../advance_dart.dart';

class OrderLineDraft {
  const OrderLineDraft({
    required this.menuId,
    required this.quantity,
    this.notes = '',
  });

  final String menuId;
  final int quantity;
  final String notes;
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.menuId,
    required this.menuName,
    required this.unitPrice,
    required this.quantity,
    this.notes,
  });

  final String id;
  final String menuId;
  final String menuName;
  final int unitPrice;
  final int quantity;
  final String? notes;

  factory OrderItem.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final menuId = row['menu_id'];
    final quantity = row['quantity'];
    final menu = _relatedRow(row['menus']);
    final menuName = menu?['name'];
    final price = menu?['price'];
    final notes = row['notes'];

    if (id == null ||
        menuId == null ||
        quantity is! num ||
        menuName is! String ||
        price is! num ||
        (notes != null && notes is! String)) {
      throw const FormatException('Invalid order item returned by Supabase.');
    }

    return OrderItem(
      id: id.toString(),
      menuId: menuId.toString(),
      menuName: menuName,
      unitPrice: price.toInt(),
      quantity: quantity.toInt(),
      notes: notes as String?,
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.tableId,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  final String id;
  final int? tableId;
  final int totalPrice;
  final OrderStatus status;
  final DateTime createdAt;
  final List<OrderItem> items;

  factory OrderModel.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final tableId = row['table_id'];
    final totalPrice = row['total_price'];
    final statusValue = row['status'];
    final createdAt = row['created_at'];
    final itemRows = row['order_items'];

    if (id == null ||
        (tableId != null && tableId is! num) ||
        totalPrice is! num ||
        statusValue is! String ||
        createdAt is! String ||
        (itemRows != null && itemRows is! List)) {
      throw const FormatException('Invalid order returned by Supabase.');
    }

    final status = OrderStatus.values.where(
      (candidate) => candidate.dbValue == statusValue,
    );
    if (status.isEmpty) {
      throw FormatException('Unknown order status: $statusValue');
    }

    return OrderModel(
      id: id.toString(),
      tableId: (tableId as num?)?.toInt(),
      totalPrice: totalPrice.toInt(),
      status: status.first,
      createdAt: DateTime.parse(createdAt),
      items: (itemRows as List<dynamic>? ?? const [])
          .map((item) => OrderItem.fromMap(Map<String, dynamic>.from(item)))
          .toList(growable: false),
    );
  }
}

Map<String, dynamic>? _relatedRow(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is List && value.isNotEmpty && value.first is Map) {
    return Map<String, dynamic>.from(value.first as Map);
  }
  return null;
}
