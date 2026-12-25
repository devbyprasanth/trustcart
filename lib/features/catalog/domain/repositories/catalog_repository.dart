import 'package:trustcart/features/catalog/domain/entities/banner_item.dart';
import 'package:trustcart/features/catalog/domain/entities/category.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';

/// Combined catalog payload returned by the repository.
class CatalogData {
  const CatalogData({
    required this.banners,
    required this.categories,
    required this.products,
  });

  final List<BannerItem> banners;
  final List<Category> categories;
  final List<Product> products;
}

/// Domain contract for fetching catalog data.
abstract interface class CatalogRepository {
  Future<CatalogData> getCatalog();
}
