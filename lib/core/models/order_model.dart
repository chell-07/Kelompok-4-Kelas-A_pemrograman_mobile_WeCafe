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
}
