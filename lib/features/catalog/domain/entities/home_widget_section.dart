import 'package:trustcart/features/catalog/domain/entities/category.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';

/// Represents one API-driven Home section widget (e.g. `catalog.widgets['W1']`).
class HomeWidgetSection {
  const HomeWidgetSection({
    required this.position,
    required this.title,
    required this.description,
    required this.widgetType,
    this.products = const [],
    this.categories = const [],
  });

  final String position;
  final String title;
  final String description;

  /// `'product'` or `'category'`.
  final String widgetType;

  final List<Product> products;
  final List<Category> categories;

  bool get isEmpty =>
      widgetType == 'category' ? categories.isEmpty : products.isEmpty;
}
