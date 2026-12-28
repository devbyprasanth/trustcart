import 'package:trustcart/features/catalog/data/models/category_model.dart';
import 'package:trustcart/features/catalog/data/models/product_model.dart';
import 'package:trustcart/features/catalog/domain/entities/home_widget_section.dart';

/// Converts one JSON entry from `catalog.widgets` into [HomeWidgetSection].
class HomeWidgetSectionModel extends HomeWidgetSection {
  const HomeWidgetSectionModel({
    required super.position,
    required super.title,
    required super.description,
    required super.widgetType,
    super.products = const [],
    super.categories = const [],
  });

  factory HomeWidgetSectionModel.fromJson(
    String key,
    Map<String, dynamic> json,
  ) {
    final type = (json['widgetType'] as String? ?? 'product').toLowerCase();
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems.whereType<Map<String, dynamic>>();

    return HomeWidgetSectionModel(
      position: json['position'] as String? ?? key,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      widgetType: type,
      products: type != 'category'
          ? items.map(ProductModel.fromJson).toList()
          : const [],
      categories: type == 'category'
          ? items.map(CategoryModel.fromJson).toList()
          : const [],
    );
  }
}
