import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:wecafe/core/models/order_item_model.dart';
import 'package:wecafe/core/models/order_status.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

/// Represents a customer order record in `public.orders`.
@freezed
abstract class OrderModel with _$OrderModel {
  const OrderModel._();

  const factory OrderModel({
    required String id,
    @JsonKey(name: 'table_id') int? tableId,
    @JsonKey(name: 'total_price') required int totalPrice,
    @JsonKey(unknownEnumValue: OrderStatus.pending)
    @Default(OrderStatus.pending)
    OrderStatus status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'user_id') String? userId,
    @JsonKey(name: 'payment_method') @Default('Qris') String paymentMethod,
    @JsonKey(name: 'is_paid') @Default(false) bool isPaid,
    @JsonKey(name: 'paid_at') DateTime? paidAt,
    @JsonKey(name: 'kitchen_completed') @Default(false) bool kitchenCompleted,
    @JsonKey(name: 'order_items')
    @Default(<OrderItemModel>[])
    List<OrderItemModel> items,
  }) = _OrderModel;

  /// Whether every item in this order has been checked off by Kitchen staff.
  bool get allKitchenItemsDone =>
      items.isNotEmpty && items.every((item) => item.isKitchenDone);

  /// Whether this order belongs in the active Kitchen Mode queue.
  bool get isInKitchenQueue => isPaid && !kitchenCompleted;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  factory OrderModel.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final tableId = row['table_id'];
    final totalPrice = row['total_price'];
    final status = row['status'];
    final createdAt = row['created_at'];
    final itemRows = row['order_items'];

    if (id == null ||
        (tableId != null && tableId is! num) ||
        totalPrice is! num ||
        status is! String ||
        createdAt is! String ||
        (itemRows != null && itemRows is! List)) {
      throw const FormatException('Invalid order returned by Supabase.');
    }

    final parsedStatus = OrderStatus.values.firstWhere(
      (candidate) => candidate.name == status,
      orElse: () => throw FormatException('Unknown order status: $status'),
    );

    final normalizedItems = (itemRows as List<dynamic>? ?? const [])
        .map((item) {
          if (item is! Map) {
            throw const FormatException(
              'Invalid order item returned by Supabase.',
            );
          }
          final itemRow = Map<String, dynamic>.from(item);
          itemRow.putIfAbsent('order_id', () => id.toString());
          itemRow['menus'] = _relatedRow(itemRow['menus']);
          return itemRow;
        })
        .toList(growable: false);

    return OrderModel.fromJson({
      ...row,
      'id': id.toString(),
      'table_id': tableId,
      'total_price': totalPrice.toInt(),
      'user_id': row['user_id'] ?? row['customer_id'],
      'is_paid': row['is_paid'] ?? parsedStatus.isPaid,
      'kitchen_completed':
          row['kitchen_completed'] ?? parsedStatus.isKitchenCompleted,
      'order_items': normalizedItems,
    });
  }
}

Map<String, dynamic>? _relatedRow(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is List && value.isNotEmpty && value.first is Map) {
    return Map<String, dynamic>.from(value.first as Map);
  }
  return null;
}
