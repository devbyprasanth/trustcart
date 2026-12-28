import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/network/api_client.dart';
import 'package:trustcart/features/catalog/data/models/banner_model.dart';
import 'package:trustcart/features/catalog/data/models/category_model.dart';
import 'package:trustcart/features/catalog/data/models/home_widget_section_model.dart';
import 'package:trustcart/features/catalog/data/models/product_model.dart';

/// Raw catalog payload from the data source.
class CatalogResponseModel {
  const CatalogResponseModel({
    required this.banners,
    required this.categories,
    required this.products,
    this.widgets = const {},
  });

  final List<BannerModel> banners;
  final List<CategoryModel> categories;
  final List<ProductModel> products;
  final Map<String, HomeWidgetSectionModel> widgets;
}

/// Abstract data source contract for fetching catalog data.
abstract interface class CatalogRemoteDataSource {
  Future<CatalogResponseModel> fetchCatalog();
}

/// Fetches catalog data through [ApiClient] (local JSON today, real API tomorrow).
class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  const CatalogRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<CatalogResponseModel> fetchCatalog() async {
    final json = await _apiClient.get(ApiConstants.catalogEndpoint);

    final rawBanners = json['banners'] as List<dynamic>? ?? const [];
    final rawCategories = json['categories'] as List<dynamic>? ?? const [];
    final rawProducts = json['products'] as List<dynamic>? ?? const [];
    final rawWidgets = json['widgets'] as Map<String, dynamic>? ?? const {};

    final banners = rawBanners
        .whereType<Map<String, dynamic>>()
        .map(BannerModel.fromJson)
        .toList();

    final categories = rawCategories
        .whereType<Map<String, dynamic>>()
        .map(CategoryModel.fromJson)
        .toList();

    final products = rawProducts
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();

    final widgets = <String, HomeWidgetSectionModel>{
      for (final entry in rawWidgets.entries)
        if (entry.value is Map<String, dynamic>)
          entry.key: HomeWidgetSectionModel.fromJson(
            entry.key,
            entry.value as Map<String, dynamic>,
          ),
    };

    return CatalogResponseModel(
      banners: banners,
      categories: categories,
      products: products,
      widgets: widgets,
    );
  }
}
