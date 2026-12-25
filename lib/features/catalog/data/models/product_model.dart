import 'package:trustcart/features/catalog/domain/entities/product.dart';

/// Data model for JSON serialization/deserialization of [Product].
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    super.originalPrice,
    required super.rating,
    required super.reviewCount,
    required super.categoryId,
    required super.imageUrl,
    super.images = const [],
    required super.inStock,
    super.badge,
    super.brand = 'TrustCart',
    super.sku = '',
    super.highlights = const [],
    super.specifications = const {},
    super.warranty = '1 Year Warranty',
    super.deliveryInfo = 'Free Delivery in 2-4 days',
    super.returnPolicy = '7 Days Replacement',
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>? ?? const [];
    final rawHighlights = json['highlights'] as List<dynamic>? ?? const [];
    final rawSpecs = json['specifications'] as Map<String, dynamic>? ?? const {};

    return ProductModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      categoryId: json['categoryId'] as String? ?? 'all',
      imageUrl: json['imageUrl'] as String? ?? '',
      images: rawImages.whereType<String>().toList(),
      inStock: json['inStock'] as bool? ?? true,
      badge: json['badge'] as String?,
      brand: json['brand'] as String? ?? 'TrustCart',
      sku: json['sku'] as String? ?? '',
      highlights: rawHighlights.whereType<String>().toList(),
      specifications: rawSpecs.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      warranty: json['warranty'] as String? ?? '1 Year Warranty',
      deliveryInfo:
          json['deliveryInfo'] as String? ?? 'Free Delivery in 2-4 days',
      returnPolicy: json['returnPolicy'] as String? ?? '7 Days Replacement',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'originalPrice': originalPrice,
        'rating': rating,
        'reviewCount': reviewCount,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'images': images,
        'inStock': inStock,
        'badge': badge,
        'brand': brand,
        'sku': sku,
        'highlights': highlights,
        'specifications': specifications,
        'warranty': warranty,
        'deliveryInfo': deliveryInfo,
        'returnPolicy': returnPolicy,
      };
}
