import 'package:trustcart/features/catalog/domain/entities/banner_item.dart';

/// Data model for JSON serialization/deserialization of [BannerItem].
class BannerModel extends BannerItem {
  const BannerModel({
    required super.id,
    required super.imageUrl,
    required super.categoryId,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? 'all',
    );
  }
}
