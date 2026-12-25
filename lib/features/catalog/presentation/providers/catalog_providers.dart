import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/network/api_client.dart';
import 'package:trustcart/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:trustcart/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';
import 'package:trustcart/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:trustcart/features/catalog/domain/usecases/get_catalog_usecase.dart';

// ---------------------------------------------------------------------------
// 1. Data & API
// ---------------------------------------------------------------------------

/// Active API client (switch ApiConstants.useLocalSampleData or override
/// this provider in tests to swap between local JSON and live HTTP).
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiConstants.useLocalSampleData
      ? LocalJsonApiClient()
      : const DioApiClient(),
);

/// Loads the full catalog (categories + products) asynchronously.
final catalogProvider = FutureProvider<CatalogData>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final dataSource = CatalogRemoteDataSourceImpl(apiClient);
  final repository = CatalogRepositoryImpl(dataSource);
  return GetCatalogUseCase(repository).call();
});

// ---------------------------------------------------------------------------
// 2. UI Filter State
// ---------------------------------------------------------------------------

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'all';

  void select(String categoryId) => state = categoryId;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(
      SelectedCategoryNotifier.new,
    );

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

// ---------------------------------------------------------------------------
// 3. Derived State (Auto-updates when catalog, category, or search changes)
// ---------------------------------------------------------------------------

final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final catalogAsync = ref.watch(catalogProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return catalogAsync.whenData((catalog) {
    return catalog.products.where((product) {
      final matchesCategory =
          selectedCategory == 'all' || product.categoryId == selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  });
});
