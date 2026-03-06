class ProductModel {
  final String id;
  final String name;
  final String category;
  final String subcategory;
  final double averageRating;
  final int reviewCount;
  final String? imageUrl;
  final bool trending;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    this.subcategory = '',
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.imageUrl,
    this.trending = false,
    required this.createdAt,
  });
}
