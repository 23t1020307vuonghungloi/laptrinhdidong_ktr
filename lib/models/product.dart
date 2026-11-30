class Product {
  final String id;
  final String name;
  final String nameEn;
  final String category;
  final String price;
  final String originalPrice;
  final String discount;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<String>? images;
  final String description;
  final String descriptionEn;

  const Product({
    required this.id,
    required this.name,
    this.nameEn = '',
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.discount,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    this.images,
    this.description = '',
    this.descriptionEn = '',
  });
}