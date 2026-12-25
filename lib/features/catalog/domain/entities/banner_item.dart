/// Domain entity representing a promotional carousel banner image.
class BannerItem {
  const BannerItem({
    required this.id,
    required this.imageUrl,
    required this.categoryId,
  });

  final String id;
  final String imageUrl;
  final String categoryId;

  bool get isNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
}
