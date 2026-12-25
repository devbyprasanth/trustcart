/// Domain entity representing a store product.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.categoryId,
    required this.imageUrl,
    this.images = const [],
    required this.inStock,
    this.badge,
    this.brand = 'TrustCart',
    this.sku = '',
    this.highlights = const [],
    this.specifications = const {},
    this.warranty = '1 Year Warranty',
    this.deliveryInfo = 'Free Delivery in 2-4 days',
    this.returnPolicy = '7 Days Replacement',
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final String categoryId;
  final String imageUrl;
  final List<String> images;
  final bool inStock;
  final String? badge;
  final String brand;
  final String sku;
  final List<String> highlights;
  final Map<String, String> specifications;
  final String warranty;
  final String deliveryInfo;
  final String returnPolicy;

  List<String> get galleryImages =>
      images.isNotEmpty ? images : [if (imageUrl.isNotEmpty) imageUrl];

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }
}
