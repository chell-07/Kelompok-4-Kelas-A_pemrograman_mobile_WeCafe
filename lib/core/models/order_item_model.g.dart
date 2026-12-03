// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    _OrderItemModel(
      id: json['id'] as String? ?? '',
      orderId: json['order_id'] as String?,
      menuId: json['menu_id'] as String,
      quantity: (json['quantity'] as num).toInt(),
      notes: json['notes'] as String?,
      isKitchenDone: json['is_kitchen_done'] as bool? ?? false,
      menu: json['menus'] == null
          ? null
          : OrderMenuDetails.fromJson(json['menus'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$OrderItemModelToJson(_OrderItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_id': instance.orderId,
      'menu_id': instance.menuId,
      'quantity': instance.quantity,
      'notes': instance.notes,
      'is_kitchen_done': instance.isKitchenDone,
      'menus': instance.menu,
    };
