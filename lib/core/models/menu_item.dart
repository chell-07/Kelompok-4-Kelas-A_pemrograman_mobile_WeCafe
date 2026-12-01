class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.isAvailable,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final bool isAvailable;
  final String? imageUrl;

  factory MenuItem.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final name = row['name'];
    final category = row['category'];
    final price = row['price'];
    final imageUrl = row['image_url'];

    if (id == null || name is! String || category is! String || price is! num) {
      throw const FormatException('Invalid menu row returned by Supabase.');
    }

    return MenuItem(
      id: id.toString(),
      name: name,
      category: category,
      price: price.toInt(),
      isAvailable: row['is_available'] as bool? ?? true,
      imageUrl: imageUrl as String?,
    );
  }
}
