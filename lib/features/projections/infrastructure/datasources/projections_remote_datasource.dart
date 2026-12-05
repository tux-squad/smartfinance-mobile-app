import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/api_client.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../dtos/projections_dtos.dart';

/// Remote REST datasource for the Projections Bounded Context.
class ProjectionsRemoteDataSource {
  const ProjectionsRemoteDataSource({required this._apiClient});

  final ApiClient _apiClient;

  Future<Result<VehicleDepreciationSummaryDto>> getPublicVehicleDepreciation(
    String vehicleId,
  ) {
    return _apiClient.get(
      '/api/v1/depreciation-projections/public/vehicle/$vehicleId',
      authenticated: false,
      parser: (json) => VehicleDepreciationSummaryDto.fromJson(
        json as Map<String, dynamic>,
      ),
    );
  }

  Future<Result<DepreciationProjectionDto>> calculateProjection(
    CalculateDepreciationRequestDto request,
  ) {
    return _apiClient.post(
      '/api/v1/depreciation-projections',
      body: request.toJson(),
      parser: (json) =>
          DepreciationProjectionDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<PaginatedResponse<DepreciationProjectionDto>>>
      getMyProjections({
    int page = 0,
    int size = 10,
  }) {
    return _apiClient.get(
      '/api/v1/depreciation-projections',
      queryParameters: {
        'page': page.toString(),
        'size': size.toString(),
      },
      parser: (json) => PaginatedResponse.fromJson(
        json as Map<String, dynamic>,
        DepreciationProjectionDto.fromJson,
      ),
    );
  }

  Future<Result<DepreciationProjectionDto>> getProjectionById(String id) {
    return _apiClient.get(
      '/api/v1/depreciation-projections/$id',
      parser: (json) =>
          DepreciationProjectionDto.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<void>> deleteProjection(String id) {
    return _apiClient.delete('/api/v1/depreciation-projections/$id');
  }
}
