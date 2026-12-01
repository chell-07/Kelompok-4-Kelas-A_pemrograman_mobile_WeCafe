// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => _OrderModel(
  id: json['id'] as String,
  tableId: (json['table_id'] as num?)?.toInt(),
  totalPrice: (json['total_price'] as num).toInt(),
  status:
      $enumDecodeNullable(
        _$OrderStatusEnumMap,
        json['status'],
        unknownValue: OrderStatus.pending,
      ) ??
      OrderStatus.pending,
  createdAt: DateTime.parse(json['created_at'] as String),
  userId: json['user_id'] as String?,
  paymentMethod: json['payment_method'] as String? ?? 'Qris',
  isPaid: json['is_paid'] as bool? ?? false,
  paidAt: json['paid_at'] == null
      ? null
      : DateTime.parse(json['paid_at'] as String),
  kitchenCompleted: json['kitchen_completed'] as bool? ?? false,
  items:
      (json['order_items'] as List<dynamic>?)
          ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrderItemModel>[],
);

Map<String, dynamic> _$OrderModelToJson(_OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'table_id': instance.tableId,
      'total_price': instance.totalPrice,
      'status': _$OrderStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
      'user_id': instance.userId,
      'payment_method': instance.paymentMethod,
      'is_paid': instance.isPaid,
      'paid_at': instance.paidAt?.toIso8601String(),
      'kitchen_completed': instance.kitchenCompleted,
      'order_items': instance.items,
    };

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.served: 'served',
  OrderStatus.paid: 'paid',
};
