import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_item_model.freezed.dart';
part 'order_item_model.g.dart';

@freezed
abstract class OrderItemModel with _$OrderItemModel {
  const OrderItemModel._();

  const factory OrderItemModel({
    @Default('') String id,
    @JsonKey(name: 'order_id') String? orderId,
    @JsonKey(name: 'menu_id') required String menuId,
    required int quantity,
    String? notes,
    @JsonKey(name: 'is_kitchen_done') @Default(false) bool isKitchenDone,
    @JsonKey(name: 'menus') OrderMenuDetails? menu,
  }) = _OrderItemModel;

  String get menuName => menu?.name ?? menuId;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
}

class OrderMenuDetails {
  const OrderMenuDetails({required this.name, required this.price});

  final String name;
  final int price;

  factory OrderMenuDetails.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final price = json['price'];
    if (name is! String || price is! num) {
      throw const FormatException('Invalid menu details in order item.');
    }

    return OrderMenuDetails(name: name, price: price.toInt());
  }

  Map<String, dynamic> toJson() => {'name': name, 'price': price};
}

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
