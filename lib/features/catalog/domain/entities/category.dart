/// Domain entity representing a product category.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String icon;
  final String imageUrl;

  bool get isNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
}
