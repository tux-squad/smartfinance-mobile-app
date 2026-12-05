import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../../catalog/infrastructure/dtos/vehicle_dto.dart';
import '../dtos/partner_dtos.dart';

/// Remote REST datasource for partner dealerships and financial entities.
class PartnersRemoteDataSource {
  const PartnersRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<PaginatedResponse<DealershipDto>>> getDealerships({
    String? search,
    int page = 0,
    int size = 10,
  }) {
    final query = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
      'sort': 'name,asc',
      if (search != null) 'search': search,
    };

    return _apiClient.get(
      '/api/v1/dealerships',
      authenticated: false,
      queryParameters: query,
      parser: (json) => PaginatedResponse.fromJson(
        json as Map<String, dynamic>,
        DealershipDto.fromJson,
      ),
    );
  }

  Future<Result<DealershipDto>> getDealershipById(String id) {
    return _apiClient.get(
      '/api/v1/dealerships/$id',
      authenticated: false,
      parser: (json) => DealershipDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<VehicleDto>>> getDealershipVehicles(String dealershipId) {
    return _apiClient.get(
      '/api/v1/dealerships/$dealershipId/vehicles',
      authenticated: false,
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(VehicleDto.fromJson)
          .toList(),
    );
  }

  Future<Result<List<FinancialEntityDto>>> getFinancialEntities() {
    return _apiClient.get(
      '/api/v1/financial-entities',
      parser: (json) => (json as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(FinancialEntityDto.fromJson)
          .toList(),
    );
  }

  Future<Result<FinancialEntityDto>> getFinancialEntityById(String id) {
    return _apiClient.get(
      '/api/v1/financial-entities/$id',
      parser: (json) =>
          FinancialEntityDto.fromJson(json as Map<String, dynamic>),
    );
  }
}
