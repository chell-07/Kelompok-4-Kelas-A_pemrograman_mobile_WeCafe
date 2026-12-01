import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_item_model.freezed.dart';
part 'order_item_model.g.dart';

/// Embedded menu snapshot returned when joining `order_items` with `menus`.
@freezed
abstract class OrderMenuSnippet with _$OrderMenuSnippet {
  const factory OrderMenuSnippet({
    required String name,
    @Default(0) int price,
  }) = _OrderMenuSnippet;

  factory OrderMenuSnippet.fromJson(Map<String, dynamic> json) =>
      _$OrderMenuSnippetFromJson(json);
}

/// Represents an individual line item in `public.order_items`.
@freezed
abstract class OrderItemModel with _$OrderItemModel {
  const factory OrderItemModel({
    required String id,
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'menu_id') required String menuId,
    required int quantity,
    String? notes,
    @JsonKey(name: 'is_kitchen_done') @Default(false) bool isKitchenDone,
    @JsonKey(name: 'menus') OrderMenuSnippet? menu,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _OrderItemModel;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
}
