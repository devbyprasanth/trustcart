/// Supported redirection targets when a user taps a promotional banner.
enum BannerLinkType {
  product,
  category,
  custom;

  static BannerLinkType fromString(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'product' => BannerLinkType.product,
      'custom' => BannerLinkType.custom,
      _ => BannerLinkType.category,
    };
  }
}

/// Domain entity representing a promotional carousel banner image and link.
class BannerItem {
  const BannerItem({
    required this.id,
    required this.imageUrl,
    this.linkType = BannerLinkType.category,
    this.linkValue = 'all',
  });

  final String id;
  final String imageUrl;
  final BannerLinkType linkType;

  /// Product ID for [BannerLinkType.product], category ID for
  /// [BannerLinkType.category], or external URL for [BannerLinkType.custom].
  final String linkValue;

  String get categoryId =>
      linkType == BannerLinkType.category ? linkValue : 'all';

  bool get isNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
}
