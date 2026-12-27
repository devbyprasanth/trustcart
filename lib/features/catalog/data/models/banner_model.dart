import 'package:trustcart/features/catalog/domain/entities/banner_item.dart';

/// Data model for JSON serialization/deserialization of [BannerItem].
class BannerModel extends BannerItem {
  const BannerModel({
    required super.id,
    required super.imageUrl,
    super.linkType,
    super.linkValue,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    final linkType = BannerLinkType.fromString(json['linkType'] as String?);
    final linkValue =
        (json['linkValue'] as String?) ??
        (json['categoryId'] as String?) ??
        'all';

    return BannerModel(
      id: json['id'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      linkType: linkType,
      linkValue: linkValue,
    );
  }
}
