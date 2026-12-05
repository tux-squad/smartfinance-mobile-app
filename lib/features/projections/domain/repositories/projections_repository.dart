import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../entities/depreciation_entities.dart';

/// Repository contract for vehicle depreciation projections.
abstract interface class ProjectionsRepository {
  Future<Result<VehicleDepreciationSummary>> getPublicVehicleDepreciation(
    String vehicleId,
  );

  Future<Result<DepreciationProjection>> calculateProjection(
    CalculateDepreciationCommand command,
  );

  Future<Result<PaginatedResponse<DepreciationProjection>>> getMyProjections({
    int page = 0,
    int size = 10,
  });

  Future<Result<DepreciationProjection>> getProjectionById(String id);

  Future<Result<void>> deleteProjection(String id);
}
