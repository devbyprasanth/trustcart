import 'package:trustcart/features/catalog/domain/entities/banner_item.dart';
import 'package:trustcart/features/catalog/domain/entities/category.dart';
import 'package:trustcart/features/catalog/domain/entities/home_widget_section.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';

/// Combined catalog payload returned by the repository.
class CatalogData {
  const CatalogData({
    required this.banners,
    required this.categories,
    required this.products,
    this.widgets = const {},
  });

  final List<BannerItem> banners;
  final List<Category> categories;
  final List<Product> products;
  final Map<String, HomeWidgetSection> widgets;
}

/// Domain contract for fetching catalog data.
abstract interface class CatalogRepository {
  Future<CatalogData> getCatalog();
}
