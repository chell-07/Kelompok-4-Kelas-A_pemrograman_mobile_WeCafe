// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderMenuSnippet _$OrderMenuSnippetFromJson(Map<String, dynamic> json) =>
    _OrderMenuSnippet(
      name: json['name'] as String,
      price: (json['price'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$OrderMenuSnippetToJson(_OrderMenuSnippet instance) =>
    <String, dynamic>{'name': instance.name, 'price': instance.price};

_OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    _OrderItemModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      menuId: json['menu_id'] as String,
      quantity: (json['quantity'] as num).toInt(),
      notes: json['notes'] as String?,
      isKitchenDone: json['is_kitchen_done'] as bool? ?? false,
      menu: json['menus'] == null
          ? null
          : OrderMenuSnippet.fromJson(json['menus'] as Map<String, dynamic>),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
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
      'created_at': instance.createdAt?.toIso8601String(),
    };
