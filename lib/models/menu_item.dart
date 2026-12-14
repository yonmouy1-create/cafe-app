import 'json_utils.dart';

class SizeOption {
  final String name;
  final double price;
  const SizeOption({required this.name, required this.price});

  factory SizeOption.fromJson(Map<String, dynamic> j) =>
      SizeOption(name: j['name'] as String, price: toDouble(j['price']));
}

class MenuCategory {
  final int id;
  final String name;
  const MenuCategory({required this.id, required this.name});

  factory MenuCategory.fromJson(Map<String, dynamic> j) =>
      MenuCategory(id: toInt(j['id']), name: j['name'] as String);
}

class MenuItem {
  final int id;
  final String name;
  final String description;
  final double price;
  final double rating;
  final int ratingCount;
  final String? imageUrl;
  final bool available;
  final bool isPopular;
  final List<SizeOption> sizes;
  final List<String> milkOptions;
  final int? categoryId;
  final String? categoryName;
  final bool isFavorite;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.ratingCount,
    required this.imageUrl,
    required this.available,
    required this.isPopular,
    required this.sizes,
    required this.milkOptions,
    required this.categoryId,
    required this.categoryName,
    required this.isFavorite,
  });

  factory MenuItem.fromJson(Map<String, dynamic> j) {
    final cat = j['category'];
    return MenuItem(
      id: toInt(j['id']),
      name: j['name'] as String,
      description: (j['description'] ?? '') as String,
      price: toDouble(j['price']),
      rating: toDouble(j['rating']),
      ratingCount: toInt(j['rating_count']),
      imageUrl: j['image_url'] as String?,
      available: j['available'] != false,
      isPopular: j['is_popular'] == true,
      sizes: ((j['sizes'] ?? []) as List)
          .map((e) => SizeOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      milkOptions:
          ((j['milk_options'] ?? []) as List).map((e) => '$e').toList(),
      categoryId: j['category_id'] == null ? null : toInt(j['category_id']),
      categoryName: cat is Map ? cat['name'] as String? : null,
      isFavorite: j['is_favorite'] == true,
    );
  }

  MenuItem copyWith({bool? isFavorite}) => MenuItem(
        id: id,
        name: name,
        description: description,
        price: price,
        rating: rating,
        ratingCount: ratingCount,
        imageUrl: imageUrl,
        available: available,
        isPopular: isPopular,
        sizes: sizes,
        milkOptions: milkOptions,
        categoryId: categoryId,
        categoryName: categoryName,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}
