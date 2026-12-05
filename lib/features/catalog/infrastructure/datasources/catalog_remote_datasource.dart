import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/value_objects/catalog_value_objects.dart';
import '../dtos/vehicle_dto.dart';

/// Remote REST datasource for public Catalog endpoints.
class CatalogRemoteDataSource {
  const CatalogRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<List<String>>> getBrands() {
    return _apiClient.get(
      '/api/v1/vehicles/brands',
      authenticated: false,
      parser: (json) => (json as List<dynamic>).whereType<String>().toList(),
    );
  }

  Future<Result<PaginatedResponse<VehicleDto>>> getVehicles(
    VehicleFilter filter,
  ) {
    final query = <String, String>{
      'page': filter.page.toString(),
      'size': filter.size.toString(),
      'sort': filter.sort,
      if (filter.brand != null) 'brand': filter.brand!,
      if (filter.model != null) 'model': filter.model!,
      if (filter.minPrice != null) 'minPrice': filter.minPrice.toString(),
      if (filter.maxPrice != null) 'maxPrice': filter.maxPrice.toString(),
      if (filter.minYear != null) 'minYear': filter.minYear.toString(),
      if (filter.maxYear != null) 'maxYear': filter.maxYear.toString(),
      if (filter.condition != null) 'condition': filter.condition!.apiValue,
    };

    return _apiClient.get(
      '/api/v1/vehicles',
      authenticated: false,
      queryParameters: query,
      parser: (json) => PaginatedResponse.fromJson(
        json as Map<String, dynamic>,
        VehicleDto.fromJson,
      ),
    );
  }

  Future<Result<VehicleDto>> getVehicleById(String vehicleId) {
    return _apiClient.get(
      '/api/v1/vehicles/$vehicleId',
      authenticated: false,
      parser: (json) => VehicleDto.fromJson(json as Map<String, dynamic>),
    );
  }
}
