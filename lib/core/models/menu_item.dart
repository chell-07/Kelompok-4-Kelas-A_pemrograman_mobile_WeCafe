import 'package:freezed_annotation/freezed_annotation.dart';

part 'menu_item.freezed.dart';
part 'menu_item.g.dart';

/// Represents a menu item from `public.menus`.
///
/// The Supabase `public.menus` table does not have a `description` column.
@freezed
abstract class MenuItem with _$MenuItem {
  const factory MenuItem({
    required String id,
    required String name,
    required String category,
    required int price,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'is_available') @Default(true) bool isAvailable,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _MenuItem;

  factory MenuItem.fromJson(Map<String, dynamic> json) =>
      _$MenuItemFromJson(json);

  factory MenuItem.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final name = row['name'];
    final category = row['category'];
    final price = row['price'];
    final imageUrl = row['image_url'];
    final isAvailable = row['is_available'];

    if (id == null ||
        name is! String ||
        category is! String ||
        price is! num ||
        (imageUrl != null && imageUrl is! String) ||
        (isAvailable != null && isAvailable is! bool)) {
      throw const FormatException('Invalid menu row returned by Supabase.');
    }

    return MenuItem.fromJson({
      ...row,
      'id': id.toString(),
      'price': price.toInt(),
    });
  }
}
