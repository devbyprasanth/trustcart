import 'package:trustcart/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:trustcart/features/catalog/domain/repositories/catalog_repository.dart';

/// Repository implementation bridging [CatalogRemoteDataSource] and domain layer.
class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._remoteDataSource);

  final CatalogRemoteDataSource _remoteDataSource;

  @override
  Future<CatalogData> getCatalog() async {
    final response = await _remoteDataSource.fetchCatalog();
    return CatalogData(
      banners: response.banners,
      categories: response.categories,
      products: response.products,
      widgets: response.widgets,
    );
  }
}
