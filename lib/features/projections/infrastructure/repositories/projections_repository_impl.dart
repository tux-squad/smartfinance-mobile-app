import '../../../../core/domain/result/result.dart';
import '../../../../core/infrastructure/network/paginated_response.dart';
import '../../domain/entities/depreciation_entities.dart';
import '../../domain/repositories/projections_repository.dart';
import '../datasources/projections_remote_datasource.dart';
import '../dtos/projections_dtos.dart';

/// Concrete implementation of [ProjectionsRepository].
class ProjectionsRepositoryImpl implements ProjectionsRepository {
  const ProjectionsRepositoryImpl({required this._remoteDataSource});

  final ProjectionsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<VehicleDepreciationSummary>> getPublicVehicleDepreciation(
    String vehicleId,
  ) async {
    final result = await _remoteDataSource.getPublicVehicleDepreciation(
      vehicleId,
    );
    return switch (result) {
      Success<VehicleDepreciationSummaryDto>(:final value) =>
        Success(value.toDomain()),
      Err<VehicleDepreciationSummaryDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<DepreciationProjection>> calculateProjection(
    CalculateDepreciationCommand command,
  ) async {
    final result = await _remoteDataSource.calculateProjection(
      CalculateDepreciationRequestDto(command),
    );
    return switch (result) {
      Success<DepreciationProjectionDto>(:final value) =>
        Success(value.toDomain()),
      Err<DepreciationProjectionDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<PaginatedResponse<DepreciationProjection>>> getMyProjections({
    int page = 0,
    int size = 10,
  }) async {
    final result = await _remoteDataSource.getMyProjections(
      page: page,
      size: size,
    );
    return switch (result) {
      Success<PaginatedResponse<DepreciationProjectionDto>>(:final value) =>
        Success(
          PaginatedResponse<DepreciationProjection>(
            content: value.content.map((dto) => dto.toDomain()).toList(),
            pageNumber: value.pageNumber,
            pageSize: value.pageSize,
            totalElements: value.totalElements,
            totalPages: value.totalPages,
            isFirst: value.isFirst,
            isLast: value.isLast,
          ),
        ),
      Err<PaginatedResponse<DepreciationProjectionDto>>(:final failure) =>
        Err(failure),
    };
  }

  @override
  Future<Result<DepreciationProjection>> getProjectionById(String id) async {
    final result = await _remoteDataSource.getProjectionById(id);
    return switch (result) {
      Success<DepreciationProjectionDto>(:final value) =>
        Success(value.toDomain()),
      Err<DepreciationProjectionDto>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> deleteProjection(String id) =>
      _remoteDataSource.deleteProjection(id);
}
