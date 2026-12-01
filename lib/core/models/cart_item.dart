import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:wecafe/core/models/menu_item.dart';

part 'cart_item.freezed.dart';
part 'cart_item.g.dart';

/// Local shopping cart entry pairing a [MenuItem] with quantity and notes.
@freezed
abstract class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required MenuItem menu,
    @Default(1) int quantity,
    String? notes,
  }) = _CartItem;

  /// Total price in IDR for this line item.
  int get subtotal => menu.price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      _$CartItemFromJson(json);
}
