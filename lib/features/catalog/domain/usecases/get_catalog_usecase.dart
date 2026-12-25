import 'package:trustcart/features/catalog/domain/repositories/catalog_repository.dart';

/// Use case for loading categories and products for the storefront.
class GetCatalogUseCase {
  const GetCatalogUseCase(this._repository);

  final CatalogRepository _repository;

  Future<CatalogData> call() => _repository.getCatalog();
}
